import 'package:dalm/l10n/l10n.dart';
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

  /// 접수 번호로 쓰는 짧은 식별자.
  String get shortId => shortIdOf(id);

  static String shortIdOf(String id) => id.split('-').first.toUpperCase();

  String displayId(AppLocalizations l10n) =>
      l10n.safetyReportDisplayId(shortId);

  String reasonLabel(AppLocalizations l10n) => switch (reasonCode) {
    'OFFENSIVE_POSTCARD' => l10n.safetyReportReasonOffensivePostcard,
    'INAPPROPRIATE_PHOTO' => l10n.safetyReportReasonInappropriatePhoto,
    'SEXUAL_OR_VIOLENT' => l10n.safetyReportReasonSexualOrViolent,
    'HATE_OR_DISCRIMINATION' => l10n.safetyReportReasonHateOrDiscrimination,
    'PERSONAL_INFORMATION' => l10n.safetyReportReasonPersonalInformation,
    'ADVERTISEMENT' => l10n.safetyReportReasonAdvertisement,
    'IMPERSONATION' => l10n.safetyReportReasonImpersonation,
    'OTHER' => l10n.safetyReportReasonOther,
    _ => l10n.safetyReportReasonUnknown,
  };

  String targetLabel(AppLocalizations l10n) => switch (targetType) {
    'PHOTO' => l10n.safetyReportTargetPhoto,
    'POSTCARD' => l10n.safetyReportTargetPostcard,
    'USER' => l10n.safetyReportTargetUser,
    _ => l10n.safetyReportTargetUnknown,
  };

  ReportHistoryStatus get historyStatus => switch (status) {
    'RESOLVED' || 'ACTION_TAKEN' || 'COMPLETED' => ReportHistoryStatus.resolved,
    'NO_VIOLATION' ||
    'REJECTED' ||
    'DISMISSED' => ReportHistoryStatus.noViolation,
    _ => ReportHistoryStatus.reviewing,
  };
}

final reportHistoryProvider =
    AsyncNotifierProvider.autoDispose<
      ReportHistoryViewModel,
      List<ReportRecord>
    >(ReportHistoryViewModel.new, retry: (_, _) => null);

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
        query: {'size': 50, 'cursor': ?cursor},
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
    final l10n = DalmL10n.current;
    if (error is! NetworkException) {
      return l10n.safetyReportHistoryErrorGeneric;
    }
    return switch (error.statusCode) {
      400 || 422 => l10n.safetyReportHistoryErrorCheckInfo,
      403 => l10n.safetyReportHistoryErrorForbidden,
      404 => l10n.safetyReportHistoryErrorNotFound,
      _ => error.message,
    };
  }
}

Future<ReportRecord> _getReportDetail(Dio dio, String reportId) async {
  final data = await _request(dio, 'reports/${Uri.encodeComponent(reportId)}');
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
