import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/core/storage/token_storage.dart';
import 'package:dalm/features/auth/domain/repositories/apple_auth_repository.dart';
import 'package:dalm/features/auth/domain/repositories/auth_repository.dart';
import 'package:dalm/features/auth/domain/repositories/kakao_auth_repository.dart';
import 'package:dalm/features/onboarding/domain/entities/onboarding_consents.dart';
import 'package:dalm/features/onboarding/domain/repositories/onboarding_repository.dart';

final class MemoryTokenStorage implements TokenStorage {
  MemoryTokenStorage({this.accessToken, this.refreshToken});

  String? accessToken;
  String? refreshToken;
  int clearCount = 0;

  /// 있으면 토큰을 읽을 때 던진다.
  Object? readError;

  /// 있으면 토큰을 지울 때 던진다.
  Object? clearError;

  @override
  Future<String?> readAccessToken() async {
    if (readError case final error?) throw error;
    return accessToken;
  }

  @override
  Future<String?> readRefreshToken() async {
    if (readError case final error?) throw error;
    return refreshToken;
  }

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
  }

  @override
  Future<void> clearTokens() async {
    if (clearError case final error?) throw error;
    clearCount++;
    accessToken = null;
    refreshToken = null;
  }
}

/// 진짜 저장소처럼 로그인에 성공하면 토큰부터 저장한다.
final class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(
    this._tokenStorage, {
    this.onboardingRequired = false,
    this.loginError,
    this.onLogout,
  });

  final TokenStorage _tokenStorage;
  final bool onboardingRequired;
  final Object? loginError;
  final Future<void> Function()? onLogout;
  int logoutCount = 0;

  Future<bool> _login() async {
    if (loginError case final error?) throw error;
    await _tokenStorage.saveTokens(
      accessToken: 'dalm-access',
      refreshToken: 'dalm-refresh',
    );
    return onboardingRequired;
  }

  @override
  Future<bool> loginWithApple(String identityToken) => _login();

  @override
  Future<bool> loginWithKakao(String kakaoAccessToken) => _login();

  @override
  Future<void> logout() async {
    logoutCount++;
    await onLogout?.call();
    await _tokenStorage.clearTokens();
  }
}

final class FakeKakaoAuthRepository implements KakaoAuthRepository {
  FakeKakaoAuthRepository({this.loginError, this.onUnlink});

  final Object? loginError;
  final Future<void> Function()? onUnlink;
  int unlinkCount = 0;

  @override
  Future<String> login() async {
    if (loginError case final error?) throw error;
    return 'kakao-access';
  }

  @override
  Future<void> unlink() async {
    unlinkCount++;
    await onUnlink?.call();
  }
}

final class FakeAppleAuthRepository implements AppleAuthRepository {
  FakeAppleAuthRepository({this.loginError, this.identityToken = 'apple-id'});

  final Object? loginError;
  final String? identityToken;

  @override
  Future<AppleLoginCredential> login() async {
    if (loginError case final error?) throw error;
    return AppleLoginCredential(
      authorizationCode: 'code',
      identityToken: identityToken,
    );
  }
}

final class FakeOnboardingRepository implements OnboardingRepository {
  FakeOnboardingRepository({this.error});

  final Object? error;
  final received = <OnboardingConsents>[];

  @override
  Future<void> complete(OnboardingConsents consents) async {
    received.add(consents);
    if (error case final error?) throw error;
  }
}

NetworkException serverError(int statusCode, String code) => NetworkException(
  type: NetworkExceptionType.badResponse,
  message: code,
  statusCode: statusCode,
  code: code,
);
