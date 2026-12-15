import 'package:dalm/core/network/dto/api_response_dto.dart';
import 'package:dalm/core/network/execute_api_call.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:dio/dio.dart';

import '../dtos/photo_analysis_progress_dto.dart';
import '../dtos/photo_detail_dto.dart';

abstract interface class PhotoAnalysisRemoteDataSource {
  /// 업로드한 사진의 현재 검사 상태를 조회한다.
  Future<PhotoDetailDto> getPhoto(String photoId);

  /// 서버의 검증·특징 추출 단계를 조회한다.
  Future<PhotoAnalysisProgressDto> getAnalysisProgress(String photoId);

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
          message: DalmL10n.current.photoAnalysisErrorEmptyResponse,
        );
      }

      final apiResponse = ApiResponseDto<PhotoDetailDto>.fromJson(
        responseBody,
        (json) {
          if (json is! Map) {
            throw FormatException(
              DalmL10n.current.photoAnalysisErrorInvalidData,
            );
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
          message:
              apiResponse.error?.message ??
              DalmL10n.current.photoAnalysisErrorStatusCheckFailed,
        );
      }

      return data;
    });
  }

  @override
  Future<PhotoAnalysisProgressDto> getAnalysisProgress(String photoId) {
    return executeApiCall(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        'photos/$photoId/analysis-progress',
      );
      final data = response.data?['data'];
      if (data is! Map) {
        throw FormatException(DalmL10n.current.photoAnalysisErrorInvalidData);
      }
      return PhotoAnalysisProgressDto.fromJson(Map<String, dynamic>.from(data));
    });
  }

  @override
  Future<void> deletePhoto(String photoId) {
    return executeApiCall(() async {
      await _dio.delete<void>('photos/$photoId');
    });
  }
}
