import 'package:dio/dio.dart';
import 'package:dalm/l10n/l10n.dart';

import '../../../../core/network/dto/api_response_dto.dart';
import '../../../../core/network/execute_api_call.dart';
import '../dtos/match_detail_dto.dart';

abstract interface class MatchRemoteDataSource {
  Future<MatchDetailDto> getMatchDetail(String matchId);

  Future<void> setMatchRating(String matchId, String rating);
}

final class DioMatchRemoteDataSource implements MatchRemoteDataSource {
  DioMatchRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<MatchDetailDto> getMatchDetail(String matchId) {
    return executeApiCall(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        'matches/${Uri.encodeComponent(matchId)}',
      );
      final body = response.data;
      if (body == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message: '서버 응답이 비어 있습니다.',
        );
      }
      final apiResponse = ApiResponseDto<MatchDetailDto>.fromJson(body, (json) {
        if (json is! Map) {
          throw FormatException(DalmL10n.current.matchDetailInvalidData);
        }
        return MatchDetailDto.fromJson(Map<String, dynamic>.from(json));
      });
      final data = apiResponse.data;
      if (!apiResponse.isSuccess || data == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message: apiResponse.error?.message ?? '매칭 상세를 불러오지 못했습니다.',
        );
      }
      return data;
    });
  }

  @override
  Future<void> setMatchRating(String matchId, String rating) {
    return executeApiCall(() async {
      await _dio.put<void>(
        'matches/${Uri.encodeComponent(matchId)}/rating',
        data: {'rating': rating},
      );
    });
  }
}
