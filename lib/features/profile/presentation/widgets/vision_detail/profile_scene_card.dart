import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_profile_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_analysis_card.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_analysis_progress_bar.dart';
import 'package:dalm/features/moment/domain/entities/monthly_moment_summary.dart';
import 'package:flutter/material.dart';

class ProfileSceneCard extends StatelessWidget {
  const ProfileSceneCard({super.key, required this.features});

  final List<MonthlyFeatureCount> features;

  @override
  Widget build(BuildContext context) {
    final visibleFeatures = features.take(3).toList(growable: false);
    final maxCount = visibleFeatures.isEmpty ? 1 : visibleFeatures.first.count;
    const colors = [
      DalmProfileColors.analysisBlue,
      DalmProfileColors.analysisGold,
      DalmProfileColors.analysisCoral,
    ];
    return ProfileAnalysisCard(
      title: '가장 많이 담은 장면',
      child: Column(
        children: visibleFeatures.isEmpty
            ? [
                Text(
                  '분석된 이미지 특징이 아직 없어요.',
                  style: DalmTypography.caption.copyWith(
                    color: DalmColors.textSecondary,
                    fontSize: 9,
                  ),
                ),
              ]
            : [
                for (
                  var index = 0;
                  index < visibleFeatures.length;
                  index++
                ) ...[
                  _SceneRow(
                    label: visibleFeatures[index].label,
                    value: visibleFeatures[index].count,
                    fraction: visibleFeatures[index].count / maxCount,
                    color: colors[index],
                  ),
                  if (index != visibleFeatures.length - 1)
                    const SizedBox(height: 19),
                ],
              ],
      ),
    );
  }
}

class _SceneRow extends StatelessWidget {
  const _SceneRow({
    required this.label,
    required this.value,
    required this.fraction,
    required this.color,
  });

  final String label;
  final int value;
  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 44,
          child: Padding(
            padding: const EdgeInsets.only(left: 3),
            child: Text(
              label,
              textAlign: TextAlign.left,
              style: DalmTypography.caption.copyWith(
                color: DalmColors.textWarm,
                fontSize: 9,
              ),
            ),
          ),
        ),
        SizedBox(
          width: 220,
          child: ProfileAnalysisProgressBar(
            value: fraction,
            color: color,
            backgroundColor: DalmProfileColors.analysisTrack,
          ),
        ),
        SizedBox(
          width: 30,
          child: Text(
            '$value',
            textAlign: TextAlign.end,
            style: DalmTypography.caption.copyWith(
              color: DalmColors.textPrimary,
              fontSize: 9,
            ),
          ),
        ),
      ],
    );
  }
}
