import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/core/storage/token_storage.dart';
import 'package:dalm/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:dalm/features/auth/data/dtos/auth_login_result_dto.dart';
import 'package:dalm/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:dalm/core/network/dto/token_pair_dto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Apple identityToken을 서버에 전달하고 DALM 토큰을 파싱한다', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/v1/'));

    dio.httpClientAdapter = _FakeHttpClientAdapter((options) {
      expect(options.method, 'POST');
      expect(options.uri.path, '/v1/auth/apple');
      expect(options.data, {'identity_token': 'apple-identity-token'});

      return _loginResponse();
    });

    final dataSource = DioAuthRemoteDataSource(dio);
    final result = await dataSource.loginWithApple('apple-identity-token');

    expect(result.tokens.accessToken, 'dalm-access-token');
    expect(result.tokens.refreshToken, 'dalm-refresh-token');
    expect(result.onboardingRequired, isTrue);

    dio.close(force: true);
  });

  test('카카오 액세스 토큰을 서버에 전달하고 DALM 토큰을 파싱한다', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/v1/'));

    dio.httpClientAdapter = _FakeHttpClientAdapter((options) {
      expect(options.method, 'POST');
      expect(options.uri.path, '/v1/auth/kakao');
      expect(options.data, {'access_token': 'kakao-access-token'});

      return _loginResponse();
    });

    final dataSource = DioAuthRemoteDataSource(dio);

    final result = await dataSource.loginWithKakao('kakao-access-token');

    expect(result.tokens.accessToken, 'dalm-access-token');
    expect(result.tokens.refreshToken, 'dalm-refresh-token');
    expect(result.onboardingRequired, isTrue);

    dio.close(force: true);
  });

  test('로그아웃 시 Refresh Token을 서버에 전달한다', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/v1/'));

    dio.httpClientAdapter = _FakeHttpClientAdapter((options) {
      expect(options.method, 'POST');
      expect(options.uri.path, '/v1/auth/logout');
      expect(options.data, {'refresh_token': 'dalm-refresh-token'});

      return ResponseBody.fromString('', 204);
    });

    final dataSource = DioAuthRemoteDataSource(dio);

    await dataSource.logout('dalm-refresh-token');

    dio.close(force: true);
  });

  test('서버 로그인 성공 시 백엔드에서 발급한 토큰을 저장한다', () async {
    final tokenStorage = _MemoryTokenStorage();
    final repository = AuthRepositoryImpl(
      _FakeAuthRemoteDataSource(),
      tokenStorage,
    );

    await repository.loginWithKakao('kakao-access-token');

    expect(tokenStorage.accessToken, 'dalm-access-token');
    expect(tokenStorage.refreshToken, 'dalm-refresh-token');
  });

  test('Apple 서버 로그인 성공 시 백엔드에서 발급한 토큰을 저장한다', () async {
    final tokenStorage = _MemoryTokenStorage();
    final repository = AuthRepositoryImpl(
      _FakeAuthRemoteDataSource(),
      tokenStorage,
    );

    await repository.loginWithApple('apple-identity-token');

    expect(tokenStorage.accessToken, 'dalm-access-token');
    expect(tokenStorage.refreshToken, 'dalm-refresh-token');
  });

  test('로그아웃 시 서버에서 Refresh Token을 폐기하고 로컬 토큰을 삭제한다', () async {
    final tokenStorage = _MemoryTokenStorage()
      ..accessToken = 'dalm-access-token'
      ..refreshToken = 'dalm-refresh-token';
    final dataSource = _FakeAuthRemoteDataSource();
    final repository = AuthRepositoryImpl(dataSource, tokenStorage);

    await repository.logout();

    expect(dataSource.loggedOutRefreshToken, 'dalm-refresh-token');
    expect(tokenStorage.accessToken, isNull);
    expect(tokenStorage.refreshToken, isNull);
  });

  for (final statusCode in [401, 403]) {
    test('서버에서 이미 끝난 로그인($statusCode)이면 로그아웃된 것으로 본다', () async {
      final tokenStorage = _MemoryTokenStorage()
        ..accessToken = 'dalm-access-token'
        ..refreshToken = 'dalm-refresh-token';
      final repository = AuthRepositoryImpl(
        _FakeAuthRemoteDataSource(
          logoutError: NetworkException(
            type: NetworkExceptionType.badResponse,
            message: '인증 실패',
            statusCode: statusCode,
          ),
        ),
        tokenStorage,
      );

      await repository.logout();

      expect(tokenStorage.accessToken, isNull);
      expect(tokenStorage.refreshToken, isNull);
    });
  }

  test('연결 문제나 서버 오류로 로그아웃하지 못하면 로그인을 유지한다', () async {
    for (final error in [
      const NetworkException(
        type: NetworkExceptionType.connection,
        message: '연결 없음',
      ),
      const NetworkException(
        type: NetworkExceptionType.badResponse,
        message: '서버 오류',
        statusCode: 503,
      ),
    ]) {
      final tokenStorage = _MemoryTokenStorage()
        ..accessToken = 'dalm-access-token'
        ..refreshToken = 'dalm-refresh-token';
      final repository = AuthRepositoryImpl(
        _FakeAuthRemoteDataSource(logoutError: error),
        tokenStorage,
      );

      await expectLater(repository.logout(), throwsA(same(error)));
      expect(tokenStorage.refreshToken, 'dalm-refresh-token');
    }
  });
}

typedef _RequestHandler = FutureOr<ResponseBody> Function(
  RequestOptions options,
);

final class _FakeHttpClientAdapter implements HttpClientAdapter {
  _FakeHttpClientAdapter(this._handler);

  final _RequestHandler _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return _handler(options);
  }

  @override
  void close({bool force = false}) {}
}

final class _FakeAuthRemoteDataSource implements AuthRemoteDataSource {
  _FakeAuthRemoteDataSource({this.logoutError});

  final Object? logoutError;
  String? loggedOutRefreshToken;

  @override
  Future<AuthLoginResultDto> loginWithApple(String identityToken) async {
    expect(identityToken, 'apple-identity-token');

    return const AuthLoginResultDto(
      onboardingRequired: true,
      tokens: TokenPairDto(
        accessToken: 'dalm-access-token',
        refreshToken: 'dalm-refresh-token',
      ),
    );
  }

  @override
  Future<AuthLoginResultDto> loginWithKakao(String kakaoAccessToken) async {
    expect(kakaoAccessToken, 'kakao-access-token');

    return const AuthLoginResultDto(
      onboardingRequired: true,
      tokens: TokenPairDto(
        accessToken: 'dalm-access-token',
        refreshToken: 'dalm-refresh-token',
      ),
    );
  }

  @override
  Future<void> logout(String refreshToken) async {
    loggedOutRefreshToken = refreshToken;
    if (logoutError case final error?) throw error;
  }
}

ResponseBody _loginResponse() {
  return _jsonResponse(201, {
    'data': {
      'is_new_user': true,
      'onboarding_required': true,
      'tokens': {
        'access_token': 'dalm-access-token',
        'refresh_token': 'dalm-refresh-token',
        'token_type': 'Bearer',
        'expires_in': 3600,
      },
      'user': {'id': 'user-id', 'nickname': null, 'status': 'ACTIVE'},
    },
    'error': null,
  });
}

final class _MemoryTokenStorage implements TokenStorage {
  String? accessToken;
  String? refreshToken;

  @override
  Future<String?> readAccessToken() async => accessToken;

  @override
  Future<String?> readRefreshToken() async => refreshToken;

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
    accessToken = null;
    refreshToken = null;
  }
}

ResponseBody _jsonResponse(int statusCode, Map<String, dynamic> body) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}
