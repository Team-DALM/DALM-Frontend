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
      state = const PhotoReportSubmitState(
        errorMessage: '추가 설명은 1,000자 이하로 입력해주세요.',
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
    if (error is! NetworkException) {
      return '신고를 접수하는 중 오류가 발생했습니다. 다시 시도해주세요.';
    }

    return switch (error.statusCode) {
      400 || 422 => '신고 내용을 확인해주세요.',
      403 => '이 대상을 신고할 수 없어요.',
      404 => '신고 대상을 찾을 수 없어요.',
      409 => '이미 접수된 신고입니다.',
      _ => error.message,
    };
  }
}
