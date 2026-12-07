import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/features/safety/presentation/widgets/report_status_badge.dart';
import 'package:flutter/material.dart';

class ReportDetailSummaryCard extends StatelessWidget {
  const ReportDetailSummaryCard({
    super.key,
    required this.reportId,
    required this.status,
    required this.title,
    required this.description,
  });

  final String reportId;
  final ReportHistoryStatus status;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 116,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        color: DalmColors.surface,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            reportId,
            style: DalmTypography.caption.copyWith(
              fontSize: 8,
              color: DalmColors.secondaryAction,
            ),
          ),
          const SizedBox(height: 13),
          Text(
            title,
            style: DalmTypography.bodyBold.copyWith(
              fontSize: 14,
              color: DalmColors.textInk,
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: Text(
                  description,
                  style: DalmTypography.caption.copyWith(
                    fontSize: 9,
                    color: DalmColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ReportStatusBadge(status: status),
            ],
          ),
        ],
      ),
    );
  }
}

class ReportTargetCard extends StatelessWidget {
  const ReportTargetCard({
    super.key,
    required this.targetLabel,
    required this.reason,
    required this.footerText,
  });

  final String targetLabel;
  final String reason;
  final String footerText;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: DalmColors.surface,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          Container(
            width: 72,
            height: 90,
            decoration: BoxDecoration(
              color: DalmColors.surfaceMuted,
              borderRadius: BorderRadius.circular(6),
            ),
            alignment: Alignment.center,
            child: Image.asset(
              'assets/icons/report_photo_hidden.png',
              width: 38,
              height: 42,
            ),
          ),
          const SizedBox(width: 22),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '신고 대상',
                  style: DalmTypography.caption.copyWith(
                    fontSize: 8,
                    color: DalmColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  targetLabel,
                  style: DalmTypography.bodyBold.copyWith(
                    fontSize: 11,
                    color: DalmColors.textInk,
                  ),
                ),
                const SizedBox(height: 13),
                Text(
                  reason,
                  style: DalmTypography.caption.copyWith(
                    fontSize: 9,
                    color: DalmColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 11),
                Text(
                  footerText,
                  style: DalmTypography.caption.copyWith(
                    fontSize: 8,
                    color: DalmColors.destructive,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ReportHelpCard extends StatelessWidget {
  const ReportHelpCard({super.key, this.onContact});

  final VoidCallback? onContact;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DalmColors.surface,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onContact,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '추가로 불편한 점이 있나요?',
                      style: DalmTypography.bodyBold.copyWith(
                        fontSize: 10,
                        color: DalmColors.textInk,
                      ),
                    ),
                    const SizedBox(height: 13),
                    Text(
                      '문의하기',
                      style: DalmTypography.caption.copyWith(
                        fontSize: 9,
                        color: DalmColors.secondaryAction,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: DalmColors.textWarm,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
