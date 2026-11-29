import 'package:dalm/core/network/dto/api_response_dto.dart';
import 'package:dalm/core/network/execute_api_call.dart';
import 'package:dio/dio.dart';

import '../dtos/photo_detail_dto.dart';

abstract interface class PhotoAnalysisRemoteDataSource {
  /// 업로드한 사진의 현재 검사 상태를 조회한다.
  Future<PhotoDetailDto> getPhoto(String photoId);

  /// 검증에 실패한 사진을 서버에서 삭제한다.
  Future<void> deletePhoto(String photoId);
}

final class DioPhotoAnalysisRemoteDataSource
    implements PhotoAnalysisRemoteDataSource {
  const DioPhotoAnalysisRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<PhotoDetailDto> getPhoto(String photoId) {
    return executeApiCall(() async {
      // Base URL에 /v1/이 포함되어 있다.
      final response = await _dio.get<Map<String, dynamic>>('photos/$photoId');
      final responseBody = response.data;

      if (responseBody == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message: '사진 상태 응답이 비어 있습니다.',
        );
      }

      final apiResponse = ApiResponseDto<PhotoDetailDto>.fromJson(
        responseBody,
        (json) {
          if (json is! Map) {
            throw const FormatException('사진 상태 응답의 data 형식이 올바르지 않습니다.');
          }

          return PhotoDetailDto.fromJson(Map<String, dynamic>.from(json));
        },
      );
      final data = apiResponse.data;

      if (data == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message: apiResponse.error?.message ?? '사진 상태를 확인하지 못했습니다.',
        );
      }

      return data;
    });
  }

  @override
  Future<void> deletePhoto(String photoId) {
    return executeApiCall(() async {
      await _dio.delete<void>('photos/$photoId');
    });
  }
}
