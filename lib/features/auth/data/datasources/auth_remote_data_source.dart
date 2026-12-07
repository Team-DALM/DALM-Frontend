import 'package:dio/dio.dart';

import '../../../../core/network/dto/api_response_dto.dart';
import '../../../../core/network/execute_api_call.dart';
import '../../../../core/network/interceptors/auth_interceptor.dart';
import '../dtos/auth_login_result_dto.dart';

abstract interface class AuthRemoteDataSource {
  Future<AuthLoginResultDto> loginWithApple(String identityToken);

  Future<AuthLoginResultDto> loginWithKakao(String kakaoAccessToken);

  Future<void> logout(String refreshToken);
}

final class DioAuthRemoteDataSource implements AuthRemoteDataSource {
  DioAuthRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<AuthLoginResultDto> loginWithApple(String identityToken) {
    // Apple identityToken을 DALM 로그인 API로 전달
    return _login(path: 'auth/apple', data: {'identity_token': identityToken});
  }

  @override
  Future<AuthLoginResultDto> loginWithKakao(String kakaoAccessToken) {
    // 카카오 액세스 토큰을 DALM 로그인 API로 전달
    return _login(path: 'auth/kakao', data: {'access_token': kakaoAccessToken});
  }

  @override
  Future<void> logout(String refreshToken) {
    return executeApiCall(() async {
      await _dio.post<void>(
        'auth/logout',
        data: <String, String>{'refresh_token': refreshToken},
      );
    });
  }

  Future<AuthLoginResultDto> _login({
    required String path,
    required Map<String, String> data,
  }) {
    return executeApiCall(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        path,
        data: data,
        options: Options(extra: const {AuthInterceptor.requiresAuthKey: false}),
      );

      final responseBody = response.data;

      if (responseBody == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message: '서버 응답이 비어 있습니다.',
        );
      }

      final apiResponse = ApiResponseDto<AuthLoginResultDto>.fromJson(
        responseBody,
        (json) {
          if (json is! Map) {
            throw const FormatException('로그인 응답 형식이 올바르지 않습니다.');
          }

          return AuthLoginResultDto.fromJson(Map<String, dynamic>.from(json));
        },
      );

      final result = apiResponse.data;

      if (result == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message: apiResponse.error?.message ?? '로그인에 실패했습니다.',
        );
      }

      return result;
    });
  }
}
