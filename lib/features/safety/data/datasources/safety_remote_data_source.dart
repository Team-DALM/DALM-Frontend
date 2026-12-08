import 'package:dio/dio.dart';

import '../../../../core/network/dto/api_response_dto.dart';
import '../../../../core/network/execute_api_call.dart';
import '../dtos/report_dto.dart';
import '../../domain/entities/report.dart';

abstract interface class SafetyRemoteDataSource {
  Future<void> blockUser(String userId);

  Future<ReportDto> report({
    required ReportTargetType targetType,
    required String targetId,
    required String reasonCode,
    String? detail,
  });
}

final class DioSafetyRemoteDataSource implements SafetyRemoteDataSource {
  const DioSafetyRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<void> blockUser(String userId) {
    return executeApiCall(() async {
      final response = await _dio.post<void>('blocks/$userId');

      if (response.statusCode != 204) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message: '사용자 차단 응답이 올바르지 않습니다.',
        );
      }
    });
  }

  @override
  Future<ReportDto> report({
    required ReportTargetType targetType,
    required String targetId,
    required String reasonCode,
    String? detail,
  }) {
    return executeApiCall(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        'reports',
        data: {
          'target_type': targetType.apiValue,
          'target_id': targetId,
          'reason_code': reasonCode,
          'detail': ?detail,
        },
      );
      final responseBody = response.data;

      if (response.statusCode != 201 || responseBody == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message: '신고 접수 응답이 올바르지 않습니다.',
        );
      }

      final apiResponse = ApiResponseDto<ReportDto>.fromJson(responseBody, (
        json,
      ) {
        if (json is! Map) {
          throw const FormatException('신고 접수 응답 형식이 올바르지 않습니다.');
        }

        return ReportDto.fromJson(Map<String, dynamic>.from(json));
      });
      final report = apiResponse.data;

      if (report == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message: apiResponse.error?.message ?? '신고를 접수하지 못했습니다.',
        );
      }

      return report;
    });
  }
}
