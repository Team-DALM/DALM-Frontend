import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/features/safety/presentation/view_models/report_history_view_model.dart';
import 'package:dalm/features/safety/presentation/widgets/report_detail_cards.dart';
import 'package:dalm/features/safety/presentation/widgets/report_inquiry_dialog.dart';
import 'package:dalm/features/safety/presentation/widgets/report_process_timeline.dart';
import 'package:dalm/features/safety/presentation/widgets/report_status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ReportDetailScreen extends ConsumerWidget {
  const ReportDetailScreen({
    super.key,
    required this.reportId,
    this.onContact,
  });

  final String reportId;
  final VoidCallback? onContact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = reportDetailProvider(reportId);
    final state = reportId == 'preview'
        ? AsyncData(_previewReport)
        : ref.watch(provider);

    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: const DalmAppBar(
        title: '신고 내역 상세',
        showBackButton: true,
        leadingWidth: 44,
        dividerIndent: 20,
      ),
      body: SafeArea(
        top: false,
        child: state.when(
          loading: () => const _ReportDetailSkeleton(),
          error: (error, stackTrace) => _ReportDetailError(
            message: ReportHistoryViewModel.messageFor(error),
            onRetry: () => ref.invalidate(provider),
          ),
          data: (report) => _ReportDetailContent(
            report: report,
            onContact: onContact,
          ),
        ),
      ),
    );
  }
}

final _previewReport = ReportRecord(
  id: 'preview-2026-001',
  targetType: 'PHOTO',
  targetId: 'preview-photo',
  reasonCode: 'INAPPROPRIATE_PHOTO',
  status: 'RESOLVED',
  createdAt: DateTime(2026, 12, 7, 14, 30),
  detail: '신고 후 내 목록에서 숨김 처리됐어요.',
);

class _ReportDetailContent extends StatelessWidget {
  const _ReportDetailContent({required this.report, this.onContact});

  final ReportRecord report;
  final VoidCallback? onContact;

  @override
  Widget build(BuildContext context) {
    final status = report.historyStatus;
    final summary = _summaryFor(report);
    final steps = _stepsFor(report);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ReportDetailSummaryCard(
            reportId: report.displayId,
            status: status,
            title: summary.title,
            description: summary.description,
          ),
          const SizedBox(height: 18),
          ReportTargetCard(
            targetLabel: report.targetLabel,
            reason: report.reasonLabel,
            footerText: _targetFooter(report),
          ),
          const SizedBox(height: 30),
          Text(
            '처리 과정',
            style: DalmTypography.bodyBold.copyWith(
              fontSize: 13,
              color: DalmColors.textInk,
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: ReportProcessTimeline(steps: steps),
          ),
          const SizedBox(height: 28),
          ReportHelpCard(
            onContact:
                onContact ??
                () => showReportInquiryDialog(
                  context,
                  reportId: report.displayId,
                ),
          ),
        ],
      ),
    );
  }
}

({String title, String description}) _summaryFor(ReportRecord report) {
  return switch (report.historyStatus) {
    ReportHistoryStatus.resolved => (
      title: '${report.targetLabel}에 조치가 완료됐어요.',
      description: '운영 정책을 위반한 대상으로 확인했어요.',
    ),
    ReportHistoryStatus.noViolation => (
      title: '신고 검토가 완료됐어요.',
      description: '운영 정책 위반 사항을 확인하지 못했어요.',
    ),
    ReportHistoryStatus.reviewing => (
      title: '신고 내용을 확인하고 있어요.',
      description: '운영팀에서 신고 내용을 검토하고 있어요.',
    ),
  };
}

String _targetFooter(ReportRecord report) {
  final detail = report.detail?.trim();
  if (detail != null && detail.isNotEmpty) return detail;
  return switch (report.targetType) {
    'PHOTO' || 'POSTCARD' => '신고 후 내 목록에서 숨김 처리됐어요.',
    _ => '접수된 신고 대상을 확인하고 있어요.',
  };
}

List<ReportProcessStep> _stepsFor(ReportRecord report) {
  final steps = <ReportProcessStep>[
    ReportProcessStep(
      dateTime: _formatDateTime(report.createdAt),
      title: '신고 접수',
      description: '신고 내용을 접수했어요.',
      color: DalmColors.secondaryAction,
    ),
  ];
  if (report.status != 'PENDING') {
    final status = report.historyStatus;
    steps.add(
      ReportProcessStep(
        dateTime: '현재 상태',
        title: status.label,
        description: switch (status) {
          ReportHistoryStatus.resolved => '신고 대상에 필요한 조치를 완료했어요.',
          ReportHistoryStatus.noViolation => '운영 정책 위반 사항을 확인하지 못했어요.',
          ReportHistoryStatus.reviewing => '운영팀에서 신고 내용을 검토하고 있어요.',
        },
        color: switch (status) {
          ReportHistoryStatus.resolved => DalmColors.success,
          ReportHistoryStatus.noViolation => DalmColors.secondaryAction,
          ReportHistoryStatus.reviewing => DalmColors.emotionalAccent,
        },
      ),
    );
  }
  return steps;
}

String _formatDateTime(DateTime value) {
  final local = value.toLocal();
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '${local.month}월 ${local.day}일 · $hour:$minute';
}

class _ReportDetailError extends StatelessWidget {
  const _ReportDetailError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          TextButton(onPressed: onRetry, child: const Text('다시 시도')),
        ],
      ),
    );
  }
}

class _ReportDetailSkeleton extends StatelessWidget {
  const _ReportDetailSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
      children: const [
        _SkeletonBlock(height: 116),
        SizedBox(height: 18),
        _SkeletonBlock(height: 114),
        SizedBox(height: 30),
        _SkeletonBlock(width: 72, height: 13),
        SizedBox(height: 20),
        _SkeletonBlock(height: 170),
      ],
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({this.width, required this.height});

  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: DalmColors.border,
        borderRadius: BorderRadius.circular(9),
      ),
    );
  }
}
