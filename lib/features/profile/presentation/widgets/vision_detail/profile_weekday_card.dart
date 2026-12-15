import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_profile_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/features/moment/domain/entities/moment_summary.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_analysis_card.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// 그 달 기록을 요일별 세로 막대로 보여 준다. 가장 많은 요일만 진한 파스텔 세이지로 칠한다.
class ProfileWeekdayCard extends StatelessWidget {
  const ProfileWeekdayCard({
    super.key,
    required this.month,
    required this.records,
  });

  final DateTime month;
  final List<MomentSummary> records;

  static const double _barArea = 76;

  @override
  Widget build(BuildContext context) {
    final counts = List.filled(7, 0);
    for (final record in records) {
      final date = record.registeredAt.toLocal();
      if (date.year == month.year && date.month == month.month) {
        counts[date.weekday % 7]++;
      }
    }
    final max = counts.reduce((a, b) => a > b ? a : b);
    final peaks = [
      for (var i = 0; i < 7; i++)
        if (counts[i] == max) i,
    ];
    // 가장 많은 요일이 하나일 때만 오른쪽에 적는다.
    final l10n = context.l10n;
    final trailing = max > 0 && peaks.length == 1
        ? l10n.profileWeekdayMostOn('${peaks.single}')
        : null;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return ProfileAnalysisCard(
      title: l10n.profileWeekdayTitle,
      trailing: trailing,
      child: Semantics(
        container: true,
        label: l10n.profileWeekdaySemantics(
          counts[0],
          counts[1],
          counts[2],
          counts[3],
          counts[4],
          counts[5],
          counts[6],
        ),
        child: ExcludeSemantics(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, progress, _) => Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          '${counts[i]}',
                          style: DalmTypography.caption.copyWith(
                            fontWeight: counts[i] == max && max > 0
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: counts[i] == max && max > 0
                                ? DalmColors.textPrimary
                                : DalmColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          height: _barArea,
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              width: 22,
                              // 0장인 요일도 바닥선이 보이게 3만큼은 그린다.
                              height: max == 0
                                  ? 3
                                  : 3 +
                                        (_barArea - 3) *
                                            counts[i] /
                                            max *
                                            progress,
                              decoration: BoxDecoration(
                                color: counts[i] == max && max > 0
                                    ? DalmProfileColors.pastelSage
                                    : DalmProfileColors.pastelSageLight,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(5),
                                  bottom: Radius.circular(2),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.profileWeekdayShort('$i'),
                          style: DalmTypography.caption.copyWith(
                            color: DalmColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
