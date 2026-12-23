import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/core/storage/token_storage_provider.dart';
import 'package:dalm/features/auth/data/providers/auth_data_providers.dart';
import 'package:dalm/features/auth/domain/repositories/apple_auth_repository.dart';
import 'package:dalm/features/auth/domain/repositories/kakao_auth_repository.dart';
import 'package:dalm/features/auth/presentation/view_models/login_view_model.dart';
import 'package:dalm/features/notification/presentation/providers/fcm_registration_providers.dart';
import 'package:dalm/features/onboarding/data/providers/onboarding_data_providers.dart';
import 'package:dalm/features/onboarding/domain/entities/onboarding_consents.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/auth_fakes.dart';

const _consents = OnboardingConsents(
  age14Confirmed: true,
  serviceTermsAgreed: true,
  privacyPolicyAgreed: true,
);

void main() {
  late MemoryTokenStorage tokenStorage;
  late FakeOnboardingRepository onboarding;
  late int pushStarts;

  setUp(() {
    tokenStorage = MemoryTokenStorage();
    onboarding = FakeOnboardingRepository();
    pushStarts = 0;
  });

  ProviderContainer container({
    bool onboardingRequired = false,
    Object? serverError,
    Object? kakaoError,
    Object? appleError,
    String? identityToken = 'apple-id',
  }) {
    final result = ProviderContainer.test(
      overrides: [
        tokenStorageProvider.overrideWithValue(tokenStorage),
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository(
            tokenStorage,
            onboardingRequired: onboardingRequired,
            loginError: serverError,
          ),
        ),
        kakaoAuthRepositoryProvider.overrideWithValue(
          FakeKakaoAuthRepository(loginError: kakaoError),
        ),
        appleAuthRepositoryProvider.overrideWithValue(
          FakeAppleAuthRepository(
            loginError: appleError,
            identityToken: identityToken,
          ),
        ),
        onboardingRepositoryProvider.overrideWithValue(onboarding),
        startFcmRegistrationProvider.overrideWithValue(() async {
          pushStarts++;
        }),
      ],
    );
    // 로그인 화면이 보고 있는 동안처럼 유지한다.
    result.listen(loginViewModelProvider, (_, _) {});
    return result;
  }

  test('처음 가입하는 사람만 표시한 동의로 가입을 마친다', () async {
    final newUser = container(onboardingRequired: true);
    expect(
      await newUser
          .read(loginViewModelProvider.notifier)
          .loginWithKakao(_consents),
      KakaoLoginResult.authenticated,
    );
    expect(onboarding.received, [same(_consents)]);

    onboarding.received.clear();
    expect(
      await container()
          .read(loginViewModelProvider.notifier)
          .loginWithApple(_consents),
      AppleLoginResult.authenticated,
    );
    expect(onboarding.received, isEmpty);
    expect(tokenStorage.refreshToken, 'dalm-refresh');
  });

  test('로그인하면 이전 사용자의 데이터를 버리고 푸시 등록을 시작한다', () async {
    final ref = container();
    expect(ref.read(accountSessionProvider), 0);

    await ref.read(loginViewModelProvider.notifier).loginWithKakao(_consents);

    expect(ref.read(accountSessionProvider), 1);
    expect(pushStarts, 1);
    expect(ref.read(loginViewModelProvider), isFalse);
  });

  test('가입을 마치지 못하면 동의 기록 없는 로그인을 남기지 않는다', () async {
    onboarding = FakeOnboardingRepository(
      error: const NetworkException(
        type: NetworkExceptionType.connection,
        message: '연결 없음',
      ),
    );
    final ref = container(onboardingRequired: true);

    expect(
      await ref.read(loginViewModelProvider.notifier).loginWithKakao(_consents),
      KakaoLoginResult.failed,
    );

    expect(tokenStorage.refreshToken, isNull);
    expect(ref.read(accountSessionProvider), 0);
    expect(pushStarts, 0);
  });

  for (final (code, status, expected) in [
    ('ACCOUNT_RESTRICTED', 403, AppleLoginResult.accountRestricted),
    ('ACCOUNT_WITHDRAWN', 403, AppleLoginResult.accountWithdrawn),
    ('APPLE_LOGIN_NOT_CONFIGURED', 503, AppleLoginResult.unavailable),
    ('APPLE_API_UNAVAILABLE', 503, AppleLoginResult.temporarilyUnavailable),
    ('AUTHENTICATION_FAILED', 401, AppleLoginResult.retryableFailure),
    ('VALIDATION_ERROR', 422, AppleLoginResult.retryableFailure),
    ('INTERNAL_ERROR', 500, AppleLoginResult.failed),
  ]) {
    test('Apple 로그인 서버 오류 $code는 ${expected.name}로 나눈다', () async {
      final ref = container(serverError: serverError(status, code));
      expect(
        await ref
            .read(loginViewModelProvider.notifier)
            .loginWithApple(_consents),
        expected,
      );
      expect(ref.read(loginViewModelProvider), isFalse);
    });
  }

  for (final (code, expected) in [
    ('ACCOUNT_RESTRICTED', KakaoLoginResult.accountRestricted),
    ('ACCOUNT_WITHDRAWN', KakaoLoginResult.accountWithdrawn),
    ('INTERNAL_ERROR', KakaoLoginResult.failed),
  ]) {
    test('카카오 로그인 서버 오류 $code는 ${expected.name}로 나눈다', () async {
      final ref = container(serverError: serverError(403, code));
      expect(
        await ref
            .read(loginViewModelProvider.notifier)
            .loginWithKakao(_consents),
        expected,
      );
    });
  }

  test('로그인 창을 닫으면 취소, 인증 정보를 못 받으면 실패로 본다', () async {
    Future<KakaoLoginResult> kakao(Object error) =>
        container(kakaoError: error)
            .read(loginViewModelProvider.notifier)
            .loginWithKakao(_consents);
    Future<AppleLoginResult> apple({Object? error, String? token}) => container(
      appleError: error,
      identityToken: token,
    ).read(loginViewModelProvider.notifier).loginWithApple(_consents);

    expect(
      await kakao(const KakaoLoginCancelledException()),
      KakaoLoginResult.cancelled,
    );
    expect(
      await kakao(const KakaoLoginFailedException()),
      KakaoLoginResult.failed,
    );
    expect(
      await apple(error: const AppleLoginCancelledException()),
      AppleLoginResult.cancelled,
    );
    expect(await apple(token: null), AppleLoginResult.failed);
    expect(tokenStorage.refreshToken, isNull);
  });

  test('로그인하는 동안 다시 눌러도 한 번만 진행한다', () async {
    final notifier = container().read(loginViewModelProvider.notifier);
    final first = notifier.loginWithKakao(_consents);

    expect(
      await notifier.loginWithKakao(_consents),
      KakaoLoginResult.cancelled,
    );
    expect(
      await notifier.loginWithApple(_consents),
      AppleLoginResult.cancelled,
    );
    expect(await first, KakaoLoginResult.authenticated);
    expect(pushStarts, 1);
  });
}
