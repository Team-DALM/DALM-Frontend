import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/features/safety/presentation/widgets/report_detail_cards.dart';
import 'package:dalm/features/safety/presentation/widgets/report_process_timeline.dart';
import 'package:dalm/features/safety/presentation/widgets/report_status_badge.dart';
import 'package:flutter/material.dart';

class ReportDetailScreen extends StatelessWidget {
  const ReportDetailScreen({
    super.key,
    required this.reportId,
    this.onContact,
  });

  final String reportId;
  final VoidCallback? onContact;

  static const _steps = [
    ReportProcessStep(
      dateTime: '8월 9일 · 22:14',
      title: '신고 접수',
      description: '사진을 즉시 숨기고 검토를 시작했어요.',
      color: DalmColors.secondaryAction,
    ),
    ReportProcessStep(
      dateTime: '8월 10일 · 09:32',
      title: '운영팀 검토',
      description: '신고 사유와 서비스 정책을 확인했어요.',
      color: DalmColors.emotionalAccent,
    ),
    ReportProcessStep(
      dateTime: '8월 10일 · 11:08',
      title: '조치 완료',
      description: '위반 콘텐츠를 처리하고 사용자에게 경고했어요.',
      color: DalmColors.success,
    ),
  ];

  @override
  Widget build(BuildContext context) {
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ReportDetailSummaryCard(
                reportId: reportId,
                status: ReportHistoryStatus.resolved,
              ),
              const SizedBox(height: 18),
              const ReportTargetCard(),
              const SizedBox(height: 30),
              Text(
                '처리 과정',
                style: DalmTypography.bodyBold.copyWith(
                  fontSize: 13,
                  color: DalmColors.textInk,
                ),
              ),
              const SizedBox(height: 20),
              const Padding(
                padding: EdgeInsets.only(left: 8),
                child: ReportProcessTimeline(steps: _steps),
              ),
              const SizedBox(height: 28),
              ReportHelpCard(onContact: onContact),
            ],
          ),
        ),
      ),
    );
  }
}
