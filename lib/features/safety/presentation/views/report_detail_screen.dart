import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/features/safety/presentation/view_models/report_history_view_model.dart';
import 'package:dalm/features/safety/presentation/widgets/report_detail_cards.dart';
import 'package:dalm/features/safety/presentation/widgets/report_inquiry_dialog.dart';
import 'package:dalm/features/safety/presentation/widgets/report_process_timeline.dart';
import 'package:dalm/features/safety/presentation/widgets/report_status_badge.dart';
import 'package:dalm/features/safety/presentation/widgets/safety_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ReportDetailScreen extends ConsumerWidget {
  const ReportDetailScreen({super.key, required this.reportId, this.onContact});

  final String reportId;
  final VoidCallback? onContact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = reportDetailProvider(reportId);
    final state = ref.watch(provider);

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
          data: (report) =>
              _ReportDetailContent(report: report, onContact: onContact),
        ),
      ),
    );
  }
}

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
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ReportDetailSummaryCard(
            reportId: report.displayId,
            status: status,
            title: summary.title,
            description: summary.description,
          ),
          const SafetySectionLabel('신고 대상'),
          ReportTargetCard(
            targetLabel: report.targetLabel,
            reason: report.reasonLabel,
            footerText: _targetFooter(report),
          ),
          const SafetySectionLabel('처리 과정'),
          const SizedBox(height: 14),
          ReportProcessTimeline(steps: steps),
          const SizedBox(height: 22),
          const Divider(height: 1, color: DalmColors.border),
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
    'USER' => '신고와 함께 상대를 차단했어요.',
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
          Text(
            message,
            textAlign: TextAlign.center,
            style: DalmTypography.caption.copyWith(
              color: DalmColors.textSecondary,
            ),
          ),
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
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 40),
      children: const [
        Align(
          alignment: Alignment.centerLeft,
          child: _SkeletonBlock(width: 72, height: 10),
        ),
        SizedBox(height: 14),
        Align(
          alignment: Alignment.centerLeft,
          child: _SkeletonBlock(width: 220, height: 18),
        ),
        SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: _SkeletonBlock(width: 180, height: 10),
        ),
        SizedBox(height: 44),
        _SkeletonBlock(height: 48),
        SizedBox(height: 44),
        _SkeletonBlock(height: 96),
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
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
