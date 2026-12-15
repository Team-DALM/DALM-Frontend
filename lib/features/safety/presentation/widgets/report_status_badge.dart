import 'package:dalm/l10n/l10n.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:flutter/material.dart';

enum ReportHistoryStatus {
  resolved,
  reviewing,
  noViolation;

  String label(AppLocalizations l10n) => switch (this) {
    ReportHistoryStatus.resolved => l10n.safetyReportStatusResolved,
    ReportHistoryStatus.reviewing => l10n.safetyReportStatusReviewing,
    ReportHistoryStatus.noViolation => l10n.safetyReportStatusNoViolation,
  };

  /// 상태를 나타내는 글자색.
  Color get color => switch (this) {
    ReportHistoryStatus.resolved => DalmColors.success,
    ReportHistoryStatus.reviewing => DalmColors.emotionalAccent,
    ReportHistoryStatus.noViolation => DalmColors.secondaryAction,
  };
}
