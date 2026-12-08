import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/network_exception.dart';
import '../../../../core/network/dio_provider.dart';
import '../../../../core/network/dto/api_response_dto.dart';
import '../../../../core/network/execute_api_call.dart';
import '../widgets/report_status_badge.dart';

final class ReportRecord {
  const ReportRecord({
    required this.id,
    required this.targetType,
    required this.targetId,
    required this.reasonCode,
    required this.status,
    required this.createdAt,
    this.detail,
  });

  final String id;
  final String targetType;
  final String targetId;
  final String reasonCode;
  final String status;
  final DateTime createdAt;
  final String? detail;

  String get displayId {
    final segment = id.split('-').first.toUpperCase();
    return '신고 $segment';
  }

  String get reasonLabel => switch (reasonCode) {
    'OFFENSIVE_POSTCARD' => '불쾌하거나 부적절한 엽서',
    'INAPPROPRIATE_PHOTO' => '불쾌하거나 부적절한 사진',
    'SEXUAL_OR_VIOLENT' => '선정적이거나 폭력적인 내용',
    'HATE_OR_DISCRIMINATION' => '혐오 또는 차별적 내용',
    'PERSONAL_INFORMATION' => '개인정보 노출',
    'ADVERTISEMENT' => '광고 또는 외부 연락처 유도',
    'IMPERSONATION' => '타인의 사진 도용',
    'OTHER' => '기타',
    _ => '신고 사유 확인 중',
  };

  String get targetLabel => switch (targetType) {
    'PHOTO' => '신고한 사진',
    'POSTCARD' => '신고한 엽서',
    'USER' => '신고한 사용자',
    _ => '신고 대상',
  };

  ReportHistoryStatus get historyStatus => switch (status) {
    'RESOLVED' || 'ACTION_TAKEN' || 'COMPLETED' =>
      ReportHistoryStatus.resolved,
    'NO_VIOLATION' || 'REJECTED' || 'DISMISSED' =>
      ReportHistoryStatus.noViolation,
    _ => ReportHistoryStatus.reviewing,
  };
}

final reportHistoryProvider =
    AsyncNotifierProvider.autoDispose<ReportHistoryViewModel, List<ReportRecord>>(
      ReportHistoryViewModel.new,
      retry: (_, _) => null,
    );

final reportDetailProvider = FutureProvider.autoDispose
    .family<ReportRecord, String>((ref, reportId) async {
      return _getReportDetail(ref.read(dioProvider), reportId);
    }, retry: (_, _) => null);

final class ReportHistoryViewModel extends AsyncNotifier<List<ReportRecord>> {
  @override
  Future<List<ReportRecord>> build() => _loadAll();

  Future<void> refresh() async {
    final reports = await _loadAll();
    if (ref.mounted) state = AsyncData(reports);
  }

  Future<List<ReportRecord>> _loadAll() async {
    final dio = ref.read(dioProvider);
    final reports = <ReportRecord>[];
    final visitedCursors = <String>{};
    String? cursor;

    do {
      final data = await _request(
        dio,
        'reports',
        query: {'size': 50, if (cursor != null) 'cursor': cursor},
      );
      final items = data['items'];
      if (items is! List) {
        throw const FormatException('신고 목록 응답 형식이 올바르지 않습니다.');
      }
      reports.addAll(items.map(_parseReport));

      final hasNext = data['has_next'] as bool? ?? false;
      cursor = hasNext ? data['next_cursor'] as String? : null;
      if (hasNext) {
        final nextCursor = cursor;
        if (nextCursor == null ||
            nextCursor.isEmpty ||
            !visitedCursors.add(nextCursor)) {
          throw const FormatException('신고 목록의 다음 페이지가 올바르지 않습니다.');
        }
      }
    } while (cursor != null);

    return reports;
  }

  static String messageFor(Object error) {
    if (error is! NetworkException) {
      return '신고 내역을 처리하는 중 오류가 발생했습니다.';
    }
    return switch (error.statusCode) {
      400 || 422 => '신고 정보를 확인해주세요.',
      403 => '신고 내역을 확인할 권한이 없습니다.',
      404 => '신고 내역을 찾을 수 없습니다.',
      _ => error.message,
    };
  }
}

Future<ReportRecord> _getReportDetail(Dio dio, String reportId) async {
  final data = await _request(
    dio,
    'reports/${Uri.encodeComponent(reportId)}',
  );
  return _parseReport(data);
}

Future<Map<String, dynamic>> _request(
  Dio dio,
  String path, {
  Map<String, dynamic>? query,
}) {
  return executeApiCall(() async {
    final response = await dio.get<Map<String, dynamic>>(
      path,
      queryParameters: query,
    );
    final body = response.data;
    if (body == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        type: DioExceptionType.badResponse,
        message: '신고 응답이 비어 있습니다.',
      );
    }
    final envelope = ApiResponseDto<Map<String, dynamic>>.fromJson(body, (
      json,
    ) {
      if (json is! Map) {
        throw const FormatException('신고 응답 형식이 올바르지 않습니다.');
      }
      return Map<String, dynamic>.from(json);
    });
    final data = envelope.data;
    if (!envelope.isSuccess || data == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        type: DioExceptionType.badResponse,
        message: envelope.error?.message ?? '신고 내역을 불러오지 못했습니다.',
      );
    }
    return data;
  });
}

ReportRecord _parseReport(Object? value) {
  if (value is! Map) {
    throw const FormatException('신고 정보가 올바르지 않습니다.');
  }
  final json = Map<String, dynamic>.from(value);
  return ReportRecord(
    id: json['id'] as String,
    targetType: json['target_type'] as String,
    targetId: json['target_id'] as String,
    reasonCode: json['reason_code'] as String,
    status: json['status'] as String,
    createdAt: DateTime.parse(json['created_at'] as String),
    detail: json['detail'] as String?,
  );
}
