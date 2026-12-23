import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_profile_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/accessibility/reduced_motion.dart';
import 'package:dalm/features/moment/domain/entities/monthly_moment_summary.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_vision_section.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// 그 달 사진에서 가장 많이 읽힌 특징 다섯 가지를 보여 준다.
///
/// 막대 길이는 분석한 사진 중 그 특징이 나온 사진의 몫이고, 가장 많은 것만 먹색이다.
class ProfileSceneCard extends StatelessWidget {
  const ProfileSceneCard({
    super.key,
    required this.features,
    required this.analyzedPhotoCount,
  });

  final List<MonthlyFeatureCount> features;
  final int analyzedPhotoCount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shown = features.take(5).toList(growable: false);
    if (shown.isEmpty) {
      return ProfileVisionSection(
        label: l10n.profileSceneTitle,
        note: l10n.profileSceneEmpty,
      );
    }
    final top = shown.first;
    final total = analyzedPhotoCount > 0 ? analyzedPhotoCount : top.count;
    return ProfileVisionSection(
      label: l10n.profileSceneTitle,
      statement: l10n.profileSceneLead(top.label, top.count),
      note: analyzedPhotoCount > 0
          ? l10n.profileSceneAnalyzedCount(analyzedPhotoCount)
          : null,
      child: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, feature) in shown.indexed) ...[
              if (index > 0) const SizedBox(height: 12),
              _FeatureBar(
                feature: feature,
                share: total > 0
                    ? (feature.count / total).clamp(0, 1).toDouble()
                    : 0,
                // 같은 장수로 맨 앞인 특징이 여럿이면 모두 진하게 그린다.
                isTop: feature.count == top.count,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FeatureBar extends StatelessWidget {
  const _FeatureBar({
    required this.feature,
    required this.share,
    required this.isTop,
  });

  final MonthlyFeatureCount feature;
  final double share;
  final bool isTop;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = DalmTypography.body.copyWith(
      fontSize: 15,
      height: 21 / 15,
      fontWeight: isTop ? FontWeight.w600 : FontWeight.w400,
      color: DalmColors.textPrimary,
    );
    return Semantics(
      container: true,
      label: l10n.profileSceneCellSemantics(feature.label, feature.count),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: Text(feature.label, style: style)),
                const SizedBox(width: 12),
                Text(
                  l10n.profilePhotoCountCompact(feature.count),
                  style: style.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            // 처음 그릴 때 막대가 0에서 제 길이까지 자란다.
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: share),
              duration: prefersReducedMotion(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              builder: (context, width, _) => SizedBox(
                height: 4,
                child: FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: width,
                  child: ColoredBox(
                    color: isTop
                        ? DalmColors.textPrimary
                        : DalmProfileColors.chartRest,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
