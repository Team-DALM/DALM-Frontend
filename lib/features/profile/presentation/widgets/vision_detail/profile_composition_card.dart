import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_profile_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_analysis_card.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_analysis_progress_bar.dart';
import 'package:dalm/features/moment/domain/entities/monthly_moment_summary.dart';
import 'package:flutter/material.dart';

class ProfileCompositionCard extends StatelessWidget {
  const ProfileCompositionCard({
    super.key,
    required this.features,
    required this.analyzedPhotoCount,
  });

  final List<MonthlyFeatureCount> features;
  final int analyzedPhotoCount;

  @override
  Widget build(BuildContext context) {
    final visibleFeatures = features.take(2).toList(growable: false);
    const colors = [
      DalmProfileColors.analysisGold,
      DalmProfileColors.analysisBlue,
    ];
    return ProfileAnalysisCard(
      title: '주요 이미지 특징',
      child: Column(
        children: [
          for (var index = 0; index < visibleFeatures.length; index++) ...[
            _CompositionRow(
              label: visibleFeatures[index].label,
              value: analyzedPhotoCount == 0
                  ? 0
                  : (visibleFeatures[index].count / analyzedPhotoCount)
                        .clamp(0, 1)
                        .toDouble(),
              color: colors[index],
            ),
            if (index != visibleFeatures.length - 1) const SizedBox(height: 23),
          ],
          if (visibleFeatures.isEmpty)
            Text(
              '분석된 이미지 특징이 아직 없어요.',
              style: DalmTypography.caption.copyWith(
                color: DalmColors.textSecondary,
                fontSize: 9,
              ),
            ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '매칭에 사용된 이미지 특징을 월별로 요약한 결과예요.',
              style: DalmTypography.caption.copyWith(
                color: DalmColors.secondaryAction,
                fontSize: 8,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompositionRow extends StatelessWidget {
  const _CompositionRow({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: DalmTypography.caption.copyWith(
                  color: DalmColors.textWarm,
                  fontSize: 9,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${(value * 100).round()}%',
              style: DalmTypography.bodyBold.copyWith(
                color: DalmColors.textPrimary,
                fontSize: 10,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ProfileAnalysisProgressBar(
          value: value,
          color: color,
          backgroundColor: DalmProfileColors.analysisTrack,
        ),
      ],
    );
  }
}
