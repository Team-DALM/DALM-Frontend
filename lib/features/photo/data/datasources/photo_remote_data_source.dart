import 'package:dalm/core/network/dto/api_response_dto.dart';
import 'package:dalm/core/network/execute_api_call.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:dio/dio.dart';

import '../dtos/create_photo_data_dto.dart';

/// 사진 업로드 요청에만 적용하는 전송 제한 시간.
///
/// 크롭 사진(약 1MB)을 느린 모바일 망에서도 끝까지 보낼 수 있도록
/// 전역 sendTimeout(30초)보다 길게 둡니다.
const photoUploadSendTimeout = Duration(seconds: 120);

/// 사진 등록 API 접근 규격
abstract interface class PhotoRemoteDataSource {
  /// [onSendProgress]는 보낸 바이트와 전체 바이트로 호출된다.
  Future<CreatePhotoDataDto> uploadPhoto(
    String imagePath, {
    void Function(int sentBytes, int totalBytes)? onSendProgress,
  });
}

/// Dio를 사용하는 사진 등록 API 데이터 소스
final class DioPhotoRemoteDataSource implements PhotoRemoteDataSource {
  const DioPhotoRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<CreatePhotoDataDto> uploadPhoto(
    String imagePath, {
    void Function(int sentBytes, int totalBytes)? onSendProgress,
  }) {
    return executeApiCall(() async {
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(
          imagePath,
          contentType: _imageContentType(imagePath),
        ),
      });
      final response = await _dio.post<Map<String, dynamic>>(
        'photos',
        data: formData,
        options: Options(sendTimeout: photoUploadSendTimeout),
        onSendProgress: onSendProgress,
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

      final apiResponse = ApiResponseDto<CreatePhotoDataDto>.fromJson(
        responseBody,
        (json) {
          if (json is! Map) {
            throw FormatException(DalmL10n.current.commonInvalidServerData);
          }

          return CreatePhotoDataDto.fromJson(Map<String, dynamic>.from(json));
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
              DalmL10n.current.photoUploadErrorRegisterFailed,
        );
      }

      return data;
    });
  }

  static DioMediaType _imageContentType(String imagePath) {
    final lowerPath = imagePath.toLowerCase();
    if (lowerPath.endsWith('.png')) return DioMediaType('image', 'png');
    return DioMediaType('image', 'jpeg');
  }
}
