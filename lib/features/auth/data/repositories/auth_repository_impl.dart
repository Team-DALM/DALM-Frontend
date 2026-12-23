import '../../../../core/error/network_exception.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

final class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remoteDataSource, this._tokenStorage);

  final AuthRemoteDataSource _remoteDataSource;
  final TokenStorage _tokenStorage;

  @override
  Future<bool> loginWithApple(String identityToken) async {
    final result = await _remoteDataSource.loginWithApple(identityToken);

    // 백엔드에서 발급한 DALM 토큰 저장
    await _saveTokens(result.tokens.accessToken, result.tokens.refreshToken);
    return result.onboardingRequired;
  }

  @override
  Future<bool> loginWithKakao(String kakaoAccessToken) async {
    final result = await _remoteDataSource.loginWithKakao(kakaoAccessToken);

    // 백엔드에서 발급한 DALM 토큰 저장
    await _saveTokens(result.tokens.accessToken, result.tokens.refreshToken);
    return result.onboardingRequired;
  }

  @override
  Future<void> logout() async {
    final refreshToken = await _tokenStorage.readRefreshToken();

    if (refreshToken != null && refreshToken.isNotEmpty) {
      try {
        await _remoteDataSource.logout(refreshToken);
      } on NetworkException catch (error) {
        // 서버에서 이미 끝난 로그인이면 끊을 것이 없으니 로그아웃된 것으로 본다.
        if (error.statusCode != 401 && error.statusCode != 403) rethrow;
      }
    }

    await _tokenStorage.clearTokens();
  }

  Future<void> _saveTokens(String accessToken, String refreshToken) async {
    await _tokenStorage.saveTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
  }
}
