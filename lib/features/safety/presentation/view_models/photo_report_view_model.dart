import 'package:dalm/l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/network_exception.dart';
import '../../data/providers/safety_data_providers.dart';
import '../../domain/entities/report.dart';

final photoReportViewModelProvider =
    NotifierProvider.autoDispose<PhotoReportViewModel, PhotoReportSubmitState>(
      PhotoReportViewModel.new,
    );

final class PhotoReportSubmitState {
  const PhotoReportSubmitState({this.isSubmitting = false, this.errorMessage});

  final bool isSubmitting;
  final String? errorMessage;
}

final class PhotoReportViewModel extends Notifier<PhotoReportSubmitState> {
  @override
  PhotoReportSubmitState build() => const PhotoReportSubmitState();

  Future<Report?> submit({
    required String targetId,
    required ReportTargetType targetType,
    required String reasonCode,
    required String detail,
  }) async {
    if (state.isSubmitting) return null;

    final trimmedDetail = detail.trim();
    if (trimmedDetail.length > 1000) {
      state = PhotoReportSubmitState(
        errorMessage: DalmL10n.current.safetyReportErrorDetailTooLong,
      );
      return null;
    }

    state = const PhotoReportSubmitState(isSubmitting: true);

    try {
      final report = await ref
          .read(safetyRepositoryProvider)
          .report(
            targetId: targetId,
            targetType: targetType,
            reasonCode: reasonCode,
            detail: trimmedDetail.isEmpty ? null : trimmedDetail,
          );

      if (!ref.mounted) return report;
      state = const PhotoReportSubmitState();
      return report;
    } catch (error) {
      if (!ref.mounted) return null;
      state = PhotoReportSubmitState(errorMessage: _messageFor(error));
      return null;
    }
  }

  String _messageFor(Object error) {
    final l10n = DalmL10n.current;
    if (error is! NetworkException) {
      return l10n.safetyReportErrorGeneric;
    }

    return switch (error.statusCode) {
      400 || 422 => l10n.safetyReportErrorCheckContent,
      403 => l10n.safetyReportErrorNotAllowed,
      404 => l10n.safetyReportErrorNotFound,
      409 => l10n.safetyReportErrorDuplicate,
      _ => error.message,
    };
  }
}
