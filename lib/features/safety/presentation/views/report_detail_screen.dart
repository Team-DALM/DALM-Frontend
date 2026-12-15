import 'package:dalm/core/formatters/dalm_date.dart';
import 'package:dalm/l10n/l10n.dart';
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
      appBar: DalmAppBar(
        title: context.l10n.safetyReportDetailTitle,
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
    final l10n = context.l10n;
    final status = report.historyStatus;
    final summary = _summaryFor(l10n, report);
    final steps = _stepsFor(l10n, report);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ReportDetailSummaryCard(
            reportId: report.displayId(l10n),
            status: status,
            title: summary.title,
            description: summary.description,
          ),
          SafetySectionLabel(l10n.safetyReportDetailTargetSection),
          ReportTargetCard(
            targetLabel: report.targetLabel(l10n),
            reason: report.reasonLabel(l10n),
            footerText: _targetFooter(l10n, report),
          ),
          SafetySectionLabel(l10n.safetyReportDetailProcessSection),
          const SizedBox(height: 14),
          ReportProcessTimeline(steps: steps),
          const SizedBox(height: 22),
          const Divider(height: 1, color: DalmColors.border),
          ReportHelpCard(
            onContact:
                onContact ??
                () =>
                    showReportInquiryDialog(context, reportId: report.shortId),
          ),
        ],
      ),
    );
  }
}

({String title, String description}) _summaryFor(
  AppLocalizations l10n,
  ReportRecord report,
) {
  return switch (report.historyStatus) {
    ReportHistoryStatus.resolved => (
      title: switch (report.targetType) {
        'PHOTO' => l10n.safetyReportDetailResolvedTitlePhoto,
        'POSTCARD' => l10n.safetyReportDetailResolvedTitlePostcard,
        'USER' => l10n.safetyReportDetailResolvedTitleUser,
        _ => l10n.safetyReportDetailResolvedTitleUnknown,
      },
      description: l10n.safetyReportDetailResolvedDescription,
    ),
    ReportHistoryStatus.noViolation => (
      title: l10n.safetyReportDetailNoViolationTitle,
      description: l10n.safetyReportDetailNoViolationDescription,
    ),
    ReportHistoryStatus.reviewing => (
      title: l10n.safetyReportDetailReviewingTitle,
      description: l10n.safetyReportDetailReviewingDescription,
    ),
  };
}

String _targetFooter(AppLocalizations l10n, ReportRecord report) {
  final detail = report.detail?.trim();
  if (detail != null && detail.isNotEmpty) return detail;
  return switch (report.targetType) {
    'PHOTO' || 'POSTCARD' => l10n.safetyReportDetailFooterHidden,
    'USER' => l10n.safetyReportDetailFooterBlocked,
    _ => l10n.safetyReportDetailFooterChecking,
  };
}

List<ReportProcessStep> _stepsFor(AppLocalizations l10n, ReportRecord report) {
  final steps = <ReportProcessStep>[
    ReportProcessStep(
      dateTime: _formatDateTime(l10n, report.createdAt),
      title: l10n.safetyReportDetailStepReceivedTitle,
      description: l10n.safetyReportDetailStepReceivedDescription,
      color: DalmColors.secondaryAction,
    ),
  ];
  if (report.status != 'PENDING') {
    final status = report.historyStatus;
    steps.add(
      ReportProcessStep(
        dateTime: l10n.safetyReportDetailStepCurrent,
        title: status.label(l10n),
        description: switch (status) {
          ReportHistoryStatus.resolved =>
            l10n.safetyReportDetailStepResolvedDescription,
          ReportHistoryStatus.noViolation =>
            l10n.safetyReportDetailNoViolationDescription,
          ReportHistoryStatus.reviewing =>
            l10n.safetyReportDetailReviewingDescription,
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

String _formatDateTime(AppLocalizations l10n, DateTime value) {
  final local = value.toLocal();
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return l10n.safetyDateTime(dalmMonthDay(local), '$hour:$minute');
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
          TextButton(onPressed: onRetry, child: Text(context.l10n.commonRetry)),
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
