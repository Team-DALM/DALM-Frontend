import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:flutter/material.dart';

enum ReportHistoryStatus {
  resolved('조치 완료'),
  reviewing('검토 중'),
  noViolation('위반 없음');

  const ReportHistoryStatus(this.label);

  final String label;

  /// 상태를 나타내는 글자색.
  Color get color => switch (this) {
    ReportHistoryStatus.resolved => DalmColors.success,
    ReportHistoryStatus.reviewing => DalmColors.emotionalAccent,
    ReportHistoryStatus.noViolation => DalmColors.secondaryAction,
  };
}
