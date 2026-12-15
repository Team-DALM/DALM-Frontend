import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/features/moment/domain/entities/moment_status.dart';
import 'package:dalm/features/moment/domain/entities/moment_summary.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// 그 달 기록을 세 칸으로 요약한다: 기록한 날, 가장 길게 이어서 기록한 날,
/// 닮은 순간으로 이어진 사진. 마이페이지의 개수 칸과 같은 모양이다.
class ProfileVisionStats extends StatelessWidget {
  const ProfileVisionStats({super.key, required this.month, this.records});

  final DateTime month;

  /// 그 달 기록. 아직 못 불러왔으면 null이고 숫자 자리에 '—'를 쓴다.
  final List<MomentSummary>? records;

  @override
  Widget build(BuildContext context) {
    final days = <int>{};
    var matched = 0;
    for (final record in records ?? const <MomentSummary>[]) {
      final date = record.registeredAt.toLocal();
      if (date.year != month.year || date.month != month.month) continue;
      days.add(date.day);
      if (record.status == MomentStatus.matched || record.matchId != null) {
        matched++;
      }
    }
    var longest = 0;
    var run = 0;
    for (var day = 1; day <= 31; day++) {
      run = days.contains(day) ? run + 1 : 0;
      if (run > longest) longest = run;
    }
    final loaded = records != null;
    final l10n = context.l10n;
    final items = [
      (
        loaded ? l10n.profileVisionStatsRecordedDaysValue(days.length) : '—',
        l10n.profileVisionStatsRecordedDaysLabel,
      ),
      (
        loaded ? l10n.profileVisionStatsStreakValue(longest) : '—',
        l10n.profileVisionStatsStreakLabel,
      ),
      (
        loaded ? l10n.profileVisionStatsFoundValue(matched) : '—',
        l10n.profileStatsFoundMoments,
      ),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 22),
      child: IntrinsicHeight(
        child: Row(
          children: [
            for (final (index, (value, label)) in items.indexed) ...[
              if (index > 0)
                const VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: DalmColors.border,
                ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      value,
                      textAlign: TextAlign.center,
                      style: DalmTypography.title.copyWith(
                        fontSize: 20,
                        height: 1.2,
                        color: DalmColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: DalmTypography.caption.copyWith(
                        color: DalmColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
