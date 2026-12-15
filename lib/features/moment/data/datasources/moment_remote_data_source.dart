import 'package:dio/dio.dart';

import '../../../../core/network/dto/api_response_dto.dart';
import '../../../../core/network/execute_api_call.dart';
import '../../../../l10n/l10n.dart';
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
          'cursor': ?cursor,
          'month': ?month,
        },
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

      final apiResponse = ApiResponseDto<MomentPageDto>.fromJson(responseBody, (
        json,
      ) {
        if (json is! Map) {
          throw FormatException(DalmL10n.current.momentListInvalidData);
        }

        return MomentPageDto.fromJson(Map<String, dynamic>.from(json));
      });

      final data = apiResponse.data;

      if (data == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message:
              apiResponse.error?.message ??
              DalmL10n.current.momentListLoadFailed,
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
        queryParameters: {'month': ?month},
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
      final apiResponse = ApiResponseDto<MonthlyMomentSummaryDto>.fromJson(
        responseBody,
        (json) {
          if (json is! Map) {
            throw FormatException(
              DalmL10n.current.momentMonthlySummaryInvalidData,
            );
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
          message:
              apiResponse.error?.message ??
              DalmL10n.current.momentMonthlySummaryLoadFailed,
        );
      }
      return data;
    });
  }
}
