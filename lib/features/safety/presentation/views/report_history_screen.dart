import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/features/safety/presentation/routes/safety_routes.dart';
import 'package:dalm/features/safety/presentation/view_models/report_history_view_model.dart';
import 'package:dalm/features/safety/presentation/widgets/report_history_card.dart';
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
    final reports = state.value ?? const <ReportRecord>[];

    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: '신고 내역',
        showBackButton: true,
        leadingWidth: 44,
        dividerIndent: 20,
        infoLabel: '${reports.length}건',
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          color: DalmColors.secondaryAction,
          backgroundColor: DalmColors.surface,
          onRefresh: () => _refresh(context, ref),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: [
              Text(
                '접수한 신고를 확인해요.',
                style: DalmTypography.serifHeadline.copyWith(
                  color: DalmColors.textInk,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '사진과 엽서는 신고 즉시 숨겨지고 처리 결과를 알림으로 알려드려요.',
                style: DalmTypography.caption.copyWith(
                  fontSize: 9,
                  color: DalmColors.textSecondary,
                ),
              ),
              const SizedBox(height: 32),
              ...state.when(
                loading: () => List<Widget>.generate(
                  3,
                  (index) => const Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: _ReportHistorySkeleton(),
                  ),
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
                      displayId: report.displayId,
                      receivedAt: _formatDate(report.createdAt),
                      reason: report.reasonLabel,
                      status: report.historyStatus,
                    );
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: ReportHistoryCard(
                        item: item,
                        onTap: () => context.push(
                          SafetyRouteLocations.reportDetail(report.id),
                        ),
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

String _formatDate(DateTime value) {
  final local = value.toLocal();
  return '${local.month}월 ${local.day}일';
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
          '접수한 신고가 없어요.',
          style: DalmTypography.body.copyWith(
            color: DalmColors.textSecondary,
            fontSize: 16,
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
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          TextButton(onPressed: onRetry, child: const Text('다시 시도')),
        ],
      ),
    );
  }
}

class _ReportHistorySkeleton extends StatelessWidget {
  const _ReportHistorySkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 104,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: DalmColors.surface,
        borderRadius: BorderRadius.circular(9),
      ),
      child: const Row(
        children: [
          _SkeletonBlock(width: 72, height: 76, radius: 6),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _SkeletonBlock(width: 140, height: 8),
                SizedBox(height: 16),
                _SkeletonBlock(width: 160, height: 10),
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
