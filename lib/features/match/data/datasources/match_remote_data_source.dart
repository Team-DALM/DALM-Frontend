import 'package:dio/dio.dart';

import '../../../../core/network/dto/api_response_dto.dart';
import '../../../../core/network/execute_api_call.dart';
import '../dtos/match_detail_dto.dart';

abstract interface class MatchRemoteDataSource {
  Future<MatchDetailDto> getMatchDetail(String matchId);
}

final class DioMatchRemoteDataSource implements MatchRemoteDataSource {
  const DioMatchRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<MatchDetailDto> getMatchDetail(String matchId) {
    return executeApiCall(() async {
      final response = await _dio.get<Map<String, dynamic>>('matches/$matchId');
      final responseBody = response.data;

      if (responseBody == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message: '매칭 상세 응답이 비어 있습니다.',
        );
      }

      final apiResponse = ApiResponseDto<MatchDetailDto>.fromJson(
        responseBody,
        (json) {
          if (json is! Map) {
            throw const FormatException('매칭 상세 응답 형식이 올바르지 않습니다.');
          }

          return MatchDetailDto.fromJson(Map<String, dynamic>.from(json));
        },
      );
      final detail = apiResponse.data;

      if (detail == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message: apiResponse.error?.message ?? '매칭 정보를 불러오지 못했습니다.',
        );
      }

      return detail;
    });
  }
}
