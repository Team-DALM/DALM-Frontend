import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/features/safety/presentation/routes/safety_routes.dart';
import 'package:dalm/features/safety/presentation/widgets/report_history_card.dart';
import 'package:dalm/features/safety/presentation/widgets/report_status_badge.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ReportHistoryScreen extends StatelessWidget {
  const ReportHistoryScreen({
    super.key,
    this.items = _previewItems,
  });

  final List<ReportHistoryItem> items;

  static const _previewItems = [
    ReportHistoryItem(
      id: 'PAR-260809-041',
      receivedAt: '8월 9일',
      reason: '불쾌하거나 선정적인 사진',
      status: ReportHistoryStatus.resolved,
    ),
    ReportHistoryItem(
      id: 'PAR-260806-018',
      receivedAt: '8월 6일',
      reason: '광고 또는 외부 연락처 유도',
      status: ReportHistoryStatus.reviewing,
    ),
    ReportHistoryItem(
      id: 'PAR-260721-006',
      receivedAt: '7월 21일',
      reason: '타인의 사진 도용',
      status: ReportHistoryStatus.noViolation,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: '신고 내역',
        showBackButton: true,
        leadingWidth: 44,
        dividerIndent: 20,
        infoLabel: '${items.length}건',
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
              if (items.isEmpty)
                const _EmptyReportHistory()
              else
                ...items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: ReportHistoryCard(
                      item: item,
                      onTap: () => context.push(
                        SafetyRouteLocations.reportDetail(item.id),
                      ),
                    ),
                  ),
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
      height: 220,
      child: Center(
        child: Text(
          '접수한 신고가 없어요.',
          style: DalmTypography.body.copyWith(
            color: DalmColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
