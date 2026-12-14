import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/features/safety/presentation/widgets/safety_row.dart';
import 'package:flutter/material.dart';

/// 신고 완료 화면의 접수 정보. 카드 없이 줄로만 적는다.
class ReportResultCard extends StatelessWidget {
  const ReportResultCard({
    super.key,
    required this.reportId,
    this.processingTime = '최대 24시간',
  });

  final String reportId;
  final String processingTime;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 1, color: DalmColors.border),
        _ResultRow(label: '접수 번호', value: reportId),
        _ResultRow(label: '처리 예상', value: processingTime),
        const SizedBox(height: 16),
        Text(
          '검토 결과는 알림으로 알려드릴게요.',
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
