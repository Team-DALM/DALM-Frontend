import 'package:dalm/core/formatters/dalm_date.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:dalm/core/widgets/dalm_refresh.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/features/safety/presentation/routes/safety_routes.dart';
import 'package:dalm/features/safety/presentation/view_models/report_history_view_model.dart';
import 'package:dalm/features/safety/presentation/widgets/report_history_card.dart';
import 'package:dalm/features/safety/presentation/widgets/safety_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ReportHistoryScreen extends ConsumerWidget {
  const ReportHistoryScreen({super.key});

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(reportHistoryProvider.notifier).refresh();
    } on Object catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(ReportHistoryViewModel.messageFor(error))),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(reportHistoryProvider);
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: l10n.safetyReportHistoryTitle,
        showBackButton: true,
        leadingWidth: 44,
        dividerIndent: 20,
      ),
      body: SafeArea(
        top: false,
        child: DalmRefresh(
          onRefresh: () => _refresh(context, ref),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
            children: [
              Text(
                l10n.safetyReportHistoryDescription,
                style: DalmTypography.caption.copyWith(
                  color: DalmColors.textSecondary,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 8),
              const Divider(height: 1, color: DalmColors.border),
              ...state.when(
                loading: () => List<Widget>.generate(
                  3,
                  (index) => const _ReportHistorySkeleton(),
                ),
                error: (error, stackTrace) => [
                  _ReportHistoryError(
                    message: ReportHistoryViewModel.messageFor(error),
                    onRetry: () => _refresh(context, ref),
                  ),
                ],
                data: (reports) {
                  if (reports.isEmpty) return [const _EmptyReportHistory()];
                  return reports.map((report) {
                    final item = ReportHistoryItem(
                      id: report.id,
                      displayId: report.displayId(l10n),
                      receivedAt: dalmMonthDay(report.createdAt),
                      reason: report.reasonLabel(l10n),
                      status: report.historyStatus,
                    );
                    return ReportHistoryCard(
                      item: item,
                      onTap: () => context.push(
                        SafetyRouteLocations.reportDetail(report.id),
                      ),
                    );
                  }).toList();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyReportHistory extends StatelessWidget {
  const _EmptyReportHistory();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 700,
      child: Align(
        alignment: const Alignment(0, -0.25),
        child: Text(
          context.l10n.safetyReportHistoryEmpty,
          style: DalmTypography.body.copyWith(
            color: DalmColors.textSecondary,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}

class _ReportHistoryError extends StatelessWidget {
  const _ReportHistoryError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: DalmTypography.caption.copyWith(
              color: DalmColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          TextButton(onPressed: onRetry, child: Text(context.l10n.commonRetry)),
        ],
      ),
    );
  }
}

class _ReportHistorySkeleton extends StatelessWidget {
  const _ReportHistorySkeleton();

  @override
  Widget build(BuildContext context) {
    return const SafetyRow(
      child: Row(
        children: [
          _SkeletonBlock(width: 48, height: 48, radius: 8),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _SkeletonBlock(width: 160, height: 12),
                SizedBox(height: 10),
                _SkeletonBlock(width: 120, height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({
    required this.width,
    required this.height,
    this.radius = 4,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: DalmColors.border,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
