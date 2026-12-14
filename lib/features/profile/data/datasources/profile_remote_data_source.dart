import 'package:dalm/core/network/dto/api_response_dto.dart';
import 'package:dalm/core/network/execute_api_call.dart';
import 'package:dalm/features/profile/data/dtos/profile_dto.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:dio/dio.dart';

abstract interface class ProfileRemoteDataSource {
  Future<ProfileDto> getMyProfile();

  Future<String> getMyLoginProvider();

  Future<void> withdrawMyAccount();
}

final class DioProfileRemoteDataSource implements ProfileRemoteDataSource {
  const DioProfileRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<ProfileDto> getMyProfile() {
    return executeApiCall(() async {
      final response = await _dio.get<Map<String, dynamic>>('users/me');
      final responseBody = response.data;

      if (responseBody == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message: DalmL10n.current.commonEmptyServerResponse,
        );
      }

      final apiResponse = ApiResponseDto<ProfileDto>.fromJson(responseBody, (
        json,
      ) {
        if (json is! Map) {
          throw FormatException(
            DalmL10n.current.profileErrorInvalidProfileResponse,
          );
        }

        return ProfileDto.fromJson(Map<String, dynamic>.from(json));
      });

      final data = apiResponse.data;
      if (data == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message:
              apiResponse.error?.message ??
              DalmL10n.current.profileErrorProfileLoadFailed,
        );
      }

      return data;
    });
  }

  @override
  Future<String> getMyLoginProvider() {
    return executeApiCall(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        'users/me/login-provider',
      );
      final responseBody = response.data;

      if (responseBody == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message: DalmL10n.current.commonEmptyServerResponse,
        );
      }

      final apiResponse = ApiResponseDto<String>.fromJson(responseBody, (json) {
        if (json is! Map || json['provider'] is! String) {
          throw FormatException(
            DalmL10n.current.profileErrorInvalidLoginProviderResponse,
          );
        }
        return json['provider'] as String;
      });

      final provider = apiResponse.data;
      if (provider == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message:
              apiResponse.error?.message ??
              DalmL10n.current.profileErrorLoginProviderLoadFailed,
        );
      }

      return provider;
    });
  }

  @override
  Future<void> withdrawMyAccount() {
    return executeApiCall(() async {
      await _dio.delete<void>(
        'users/me',
        data: const <String, dynamic>{'confirmation': true},
      );
    });
  }
}
