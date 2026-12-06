import 'package:dio/dio.dart';

import '../../../../core/network/dto/api_response_dto.dart';
import '../../../../core/network/execute_api_call.dart';
import '../dtos/postcard_dto.dart';

abstract interface class PostcardRemoteDataSource {
  Future<PostcardDto> sendPostcard({
    required String matchId,
    required String content,
    required String idempotencyKey,
  });
}

final class DioPostcardRemoteDataSource implements PostcardRemoteDataSource {
  const DioPostcardRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<PostcardDto> sendPostcard({
    required String matchId,
    required String content,
    required String idempotencyKey,
  }) {
    return executeApiCall(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        'matches/$matchId/postcards',
        data: {'content': content},
        options: Options(headers: {'Idempotency-Key': idempotencyKey}),
      );
      final responseBody = response.data;

      if (response.statusCode != 201 || responseBody == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message: '엽서 발송 응답이 올바르지 않습니다.',
        );
      }

      final apiResponse = ApiResponseDto<PostcardDto>.fromJson(responseBody, (
        json,
      ) {
        if (json is! Map) {
          throw const FormatException('엽서 발송 응답 형식이 올바르지 않습니다.');
        }

        return PostcardDto.fromJson(Map<String, dynamic>.from(json));
      });
      final postcard = apiResponse.data;

      if (postcard == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message: apiResponse.error?.message ?? '엽서를 보내지 못했습니다.',
        );
      }

      return postcard;
    });
  }
}
