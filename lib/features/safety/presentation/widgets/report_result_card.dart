import 'package:dalm/l10n/l10n.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/features/safety/presentation/widgets/safety_row.dart';
import 'package:flutter/material.dart';

/// 신고 완료 화면의 접수 정보. 카드 없이 줄로만 적는다.
class ReportResultCard extends StatelessWidget {
  const ReportResultCard({
    super.key,
    required this.reportId,
    this.processingTime,
  });

  final String reportId;

  /// 비워 두면 기본 안내("최대 24시간")를 화면 언어로 보여 준다.
  final String? processingTime;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 1, color: DalmColors.border),
        _ResultRow(label: l10n.safetyReportResultNumberLabel, value: reportId),
        _ResultRow(
          label: l10n.safetyReportResultEstimateLabel,
          value: processingTime ?? l10n.safetyReportProcessingTimeDefault,
        ),
        const SizedBox(height: 16),
        Text(
          l10n.safetyReportResultNotice,
          style: DalmTypography.caption.copyWith(
            color: DalmColors.textSecondary,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SafetyRow(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Text(
              label,
              style: DalmTypography.body.copyWith(
                fontSize: 15,
                color: DalmColors.textPrimary,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: DalmTypography.body.copyWith(
                  color: DalmColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
