import 'package:dalm/l10n/l10n.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_word_text.dart';
import 'package:dalm/features/safety/presentation/widgets/report_status_badge.dart';
import 'package:dalm/features/safety/presentation/widgets/safety_row.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

/// 신고 상세 맨 위: 접수 번호와 상태, 지금 어떻게 됐는지 한 문장.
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
    return SafetyRow(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  reportId,
                  style: DalmTypography.caption.copyWith(
                    color: DalmColors.textSecondary,
                  ),
                ),
              ),
              // 알약 배지 대신 색 글자로만 상태를 적는다.
              Text(
                status.label(context.l10n),
                style: DalmTypography.caption.copyWith(
                  color: status.color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: DalmTypography.title.copyWith(
              fontSize: 18,
              height: 1.35,
              color: DalmColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          DalmWordText(
            description,
            style: DalmTypography.caption.copyWith(
              color: DalmColors.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

/// 무엇을 왜 신고했는지 한 줄.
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
    return SafetyRow(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: DalmColors.surfaceMuted,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Image.asset(
              'assets/icons/report_photo_hidden.png',
              width: 28,
              height: 28,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  targetLabel,
                  style: DalmTypography.body.copyWith(
                    fontSize: 15,
                    color: DalmColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                DalmWordText(
                  reason,
                  style: DalmTypography.caption.copyWith(
                    color: DalmColors.textSecondary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  footerText,
                  style: DalmTypography.caption.copyWith(
                    color: DalmColors.destructive,
                    height: 1.45,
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

/// 맨 아래 문의하기 줄.
class ReportHelpCard extends StatelessWidget {
  const ReportHelpCard({super.key, this.onContact});

  final VoidCallback? onContact;

  @override
  Widget build(BuildContext context) {
    return SafetyRow(
      onTap: onContact,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.safetyReportHelpTitle,
                  style: DalmTypography.body.copyWith(
                    fontSize: 15,
                    color: DalmColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.safetyReportHelpContact,
                  style: DalmTypography.caption.copyWith(
                    color: DalmColors.secondaryAction,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            CupertinoIcons.chevron_right,
            size: 15,
            color: DalmColors.textWarm,
          ),
        ],
      ),
    );
  }
}
