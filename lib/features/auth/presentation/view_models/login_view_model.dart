import 'dart:async';

import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/core/storage/token_storage_provider.dart';
import 'package:dalm/features/auth/data/providers/auth_data_providers.dart';
import 'package:dalm/features/auth/domain/repositories/apple_auth_repository.dart';
import 'package:dalm/features/auth/domain/repositories/kakao_auth_repository.dart';
import 'package:dalm/features/onboarding/data/providers/onboarding_data_providers.dart';
import 'package:dalm/features/onboarding/domain/entities/onboarding_consents.dart';
import 'package:dalm/features/notification/presentation/providers/fcm_registration_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final loginViewModelProvider =
    NotifierProvider.autoDispose<LoginViewModel, bool>(LoginViewModel.new);

enum KakaoLoginResult {
  authenticated,
  cancelled,
  accountRestricted,
  accountWithdrawn,
  failed,
}

enum AppleLoginResult {
  authenticated,
  cancelled,
  retryableFailure,
  temporarilyUnavailable,
  unavailable,
  accountRestricted,
  accountWithdrawn,
  failed,
}

final class LoginViewModel extends Notifier<bool> {
  @override
  bool build() => false;

  Future<AppleLoginResult> loginWithApple(OnboardingConsents consents) async {
    // 로그인 중 중복 클릭 방지
    if (state) return AppleLoginResult.cancelled;

    // 로그인 시작 시 로딩 상태로 전환
    state = true;

    try {
      final appleRepository = ref.read(appleAuthRepositoryProvider);
      final authRepository = ref.read(authRepositoryProvider);

      // Apple 인증 정보 발급
      final credential = await appleRepository.login();

      // identityToken 누락 확인
      final identityToken = credential.identityToken;
      if (identityToken == null || identityToken.isEmpty) {
        throw const AppleLoginFailedException();
      }

      // identityToken으로 DALM 서버 로그인
      final onboardingRequired = await authRepository.loginWithApple(
        identityToken,
      );
      if (onboardingRequired) await _completeOnboarding(consents);

      ref.read(accountSessionProvider.notifier).reset();
      unawaited(ref.read(startFcmRegistrationProvider)());

      return AppleLoginResult.authenticated;
    } on AppleLoginCancelledException {
      return AppleLoginResult.cancelled;
    } on AppleLoginFailedException {
      return AppleLoginResult.failed;
    } on NetworkException catch (error) {
      // 서버 오류 코드에 맞는 로그인 결과 반환
      return switch (error.code) {
        'AUTHENTICATION_FAILED' => AppleLoginResult.retryableFailure,
        'APPLE_API_UNAVAILABLE' => AppleLoginResult.temporarilyUnavailable,
        'ACCOUNT_RESTRICTED' => AppleLoginResult.accountRestricted,
        'ACCOUNT_WITHDRAWN' => AppleLoginResult.accountWithdrawn,
        'APPLE_LOGIN_NOT_CONFIGURED' => AppleLoginResult.unavailable,
        _ when error.statusCode == 422 => AppleLoginResult.retryableFailure,
        _ => AppleLoginResult.failed,
      };
    } on Object {
      return AppleLoginResult.failed;
    } finally {
      // 로그인 종료 시 로딩 상태 해제
      state = false;
    }
  }

  Future<KakaoLoginResult> loginWithKakao(OnboardingConsents consents) async {
    // 로그인 중 중복 클릭 방지
    if (state) return KakaoLoginResult.cancelled;

    // 로그인 시작 시 로딩 상태로 전환
    state = true;

    try {
      final kakaoRepository = ref.read(kakaoAuthRepositoryProvider);
      final authRepository = ref.read(authRepositoryProvider);

      // 카카오 로그인으로 액세스 토큰 발급
      final kakaoAccessToken = await kakaoRepository.login();

      // 카카오 액세스 토큰으로 DALM 서버 로그인
      final onboardingRequired = await authRepository.loginWithKakao(
        kakaoAccessToken,
      );
      if (onboardingRequired) await _completeOnboarding(consents);

      ref.read(accountSessionProvider.notifier).reset();
      unawaited(ref.read(startFcmRegistrationProvider)());

      return KakaoLoginResult.authenticated;
    } on KakaoLoginCancelledException {
      return KakaoLoginResult.cancelled;
    } on KakaoLoginFailedException {
      return KakaoLoginResult.failed;
    } on NetworkException catch (error) {
      // 서버 오류 코드에 맞는 로그인 결과 반환
      return switch (error.code) {
        'ACCOUNT_RESTRICTED' => KakaoLoginResult.accountRestricted,
        'ACCOUNT_WITHDRAWN' => KakaoLoginResult.accountWithdrawn,
        _ => KakaoLoginResult.failed,
      };
    } on Object {
      return KakaoLoginResult.failed;
    } finally {
      // 로그인 종료 시 로딩 상태 해제
      state = false;
    }
  }

  /// 동의 내용을 남기고 가입을 마친다.
  ///
  /// 실패하면 저장한 토큰을 지운다. 남겨 두면 다음에 앱을 켰을 때 동의 기록이
  /// 없는 계정으로 홈까지 들어가고, 홈은 아무것도 불러오지 못한다.
  Future<void> _completeOnboarding(OnboardingConsents consents) async {
    try {
      await ref.read(onboardingRepositoryProvider).complete(consents);
    } on Object {
      await ref.read(tokenStorageProvider).clearTokens();
      rethrow;
    }
  }
}
