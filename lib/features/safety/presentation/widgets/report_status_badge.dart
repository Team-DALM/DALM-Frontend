import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:flutter/material.dart';

enum ReportHistoryStatus {
  resolved('조치 완료'),
  reviewing('검토 중'),
  noViolation('위반 없음');

  const ReportHistoryStatus(this.label);

  final String label;
}

class ReportStatusBadge extends StatelessWidget {
  const ReportStatusBadge({super.key, required this.status});

  final ReportHistoryStatus status;

  Color get _foregroundColor {
    return switch (status) {
      ReportHistoryStatus.resolved => DalmColors.success,
      ReportHistoryStatus.reviewing => DalmColors.emotionalAccent,
      ReportHistoryStatus.noViolation => DalmColors.secondaryAction,
    };
  }

  @override
  Widget build(BuildContext context) {
    final foregroundColor = _foregroundColor;

    return Container(
      constraints: const BoxConstraints(minWidth: 64),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: foregroundColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        status.label,
        textAlign: TextAlign.center,
        style: DalmTypography.caption.copyWith(
          fontSize: 8,
          fontWeight: FontWeight.w700,
          color: foregroundColor,
        ),
      ),
    );
  }
}
