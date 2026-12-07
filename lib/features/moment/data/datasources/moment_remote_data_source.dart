import 'package:dio/dio.dart';

import '../../../../core/network/dto/api_response_dto.dart';
import '../../../../core/network/execute_api_call.dart';
import '../dtos/moment_page_dto.dart';
import '../dtos/monthly_moment_summary_dto.dart';

/// 순간 관련 원격 데이터 호출 규칙.
abstract interface class MomentRemoteDataSource {
  /// 상태별 순간 목록을 조회한다.
  Future<MomentPageDto> getMoments({
    required String status,
    String? cursor,
    int size = 20,
    String? month,
  });

  Future<MonthlyMomentSummaryDto> getMonthlySummary({String? month});
}

/// Dio를 사용해 순간 API를 호출하는 구현체.
final class DioMomentRemoteDataSource implements MomentRemoteDataSource {
  DioMomentRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<MomentPageDto> getMoments({
    required String status,
    String? cursor,
    int size = 20,
    String? month,
  }) {
    return executeApiCall(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        'moments',
        queryParameters: {
          'status': status,
          'size': size,
          if (cursor != null) 'cursor': cursor,
          if (month != null) 'month': month,
        },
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

      final apiResponse = ApiResponseDto<MomentPageDto>.fromJson(responseBody, (
        json,
      ) {
        if (json is! Map) {
          throw const FormatException('순간 목록 응답의 data 형식이 올바르지 않습니다.');
        }

        return MomentPageDto.fromJson(Map<String, dynamic>.from(json));
      });

      final data = apiResponse.data;

      if (data == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message: apiResponse.error?.message ?? '순간 목록을 불러오지 못했습니다.',
        );
      }

      return data;
    });
  }

  @override
  Future<MonthlyMomentSummaryDto> getMonthlySummary({String? month}) {
    return executeApiCall(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        'moments/monthly-summary',
        queryParameters: {if (month != null) 'month': month},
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
      final apiResponse = ApiResponseDto<MonthlyMomentSummaryDto>.fromJson(
        responseBody,
        (json) {
          if (json is! Map) {
            throw const FormatException('월별 시선 요약 응답 형식이 올바르지 않습니다.');
          }
          return MonthlyMomentSummaryDto.fromJson(
            Map<String, dynamic>.from(json),
          );
        },
      );
      final data = apiResponse.data;
      if (data == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message: apiResponse.error?.message ?? '월별 시선 요약을 불러오지 못했습니다.',
        );
      }
      return data;
    });
  }
}
