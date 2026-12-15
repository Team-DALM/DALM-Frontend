import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_profile_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/features/moment/domain/entities/monthly_moment_summary.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_analysis_card.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// 그 달 사진에서 읽힌 특징을 보여 준다(그래프 시안 6).
///
/// 가장 많이 나온 특징 하나를 큰 숫자와 굵은 파스텔 청색 막대로 앞세우고,
/// 그다음 네 가지는 아래 두 칸씩 작은 막대로 정리한다. 막대 길이는
/// 분석한 사진 중 그 특징이 나온 사진의 몫이다.
class ProfileSceneCard extends StatelessWidget {
  const ProfileSceneCard({
    super.key,
    required this.features,
    required this.analyzedPhotoCount,
  });

  final List<MonthlyFeatureCount> features;
  final int analyzedPhotoCount;

  /// 맨 위는 파스텔 청색, 아래 네 칸은 차례로 세이지·금색·산호·라벤더
  /// 파스텔로 칠해 항목끼리 구분되게 한다.
  static const _restColors = [
    DalmProfileColors.pastelSage,
    DalmProfileColors.pastelGold,
    DalmProfileColors.pastelCoral,
    DalmProfileColors.pastelLavender,
  ];

  /// 서버가 주는 특징 갈래 이름을 화면 언어로 바꾼다. 모르는 갈래는 적지 않는다.
  ///
  /// 이달 요약의 갈래는 `scene`, `objects`, `mood` 셋이다. 매칭의 닮은 점
  /// 5가지(`object_action`, `composition`, `color` 등)와는 다른 목록이다.
  static String? _categoryLabel(String category, AppLocalizations l10n) {
    return switch (category) {
      'scene' => l10n.profileSceneCategoryScene,
      'objects' => l10n.profileSceneCategoryObject,
      'mood' => l10n.profileSceneCategoryMood,
      _ => null,
    };
  }

  double _share(int count) {
    final total = analyzedPhotoCount > 0
        ? analyzedPhotoCount
        : features.fold(0, (max, f) => f.count > max ? f.count : max);
    if (total <= 0) return 0;
    return (count / total).clamp(0, 1).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final top = features.firstOrNull;
    final rest = features.skip(1).take(4).toList(growable: false);
    final l10n = context.l10n;
    return ProfileAnalysisCard(
      title: l10n.profileSceneTitle,
      trailing: analyzedPhotoCount > 0
          ? l10n.profileSceneAnalyzedCount(analyzedPhotoCount)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (top == null)
            Text(
              l10n.profileSceneEmpty,
              style: DalmTypography.caption.copyWith(
                color: DalmColors.textSecondary,
              ),
            )
          else ...[
            _Lead(
              feature: top,
              category: _categoryLabel(top.category, l10n),
              share: _share(top.count),
            ),
            if (rest.isNotEmpty) ...[
              const SizedBox(height: 22),
              const Divider(height: 1, color: DalmColors.border),
              const SizedBox(height: 20),
              _Grid(
                items: [
                  for (final (index, feature) in rest.indexed)
                    (
                      feature: feature,
                      color: _restColors[index],
                      share: _share(feature.count),
                    ),
                ],
              ),
            ],
          ],
          const SizedBox(height: 20),
          Text(
            l10n.profileSceneFootnote,
            style: DalmTypography.caption.copyWith(
              color: DalmColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// 처음 그릴 때 막대가 0에서 제 길이까지 자란다. 움직임 줄이기면 바로 그린다.
class _GrowingBar extends StatelessWidget {
  const _GrowingBar({
    required this.value,
    required this.color,
    required this.height,
  });

  final double value;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(height / 2);
    return ClipRRect(
      borderRadius: radius,
      child: SizedBox(
        height: height,
        child: ColoredBox(
          color: DalmColors.border,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, width, _) => FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: width,
              child: DecoratedBox(
                decoration: BoxDecoration(color: color, borderRadius: radius),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Lead extends StatelessWidget {
  const _Lead({required this.feature, required this.share, this.category});

  final MonthlyFeatureCount feature;
  final String? category;
  final double share;

  /// 문구에서 굵게 칠할 자리를 찾으려고 넣는 표시(객체 치환 문자).
  static const _slot = '\u{FFFC}';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final percent = (share * 100).round();
    // 특징 이름만 굵게 칠하려고, 이름 자리에 표시를 넣어 받은 문장을 앞뒤로 나눈다.
    final sentence = category == null
        ? l10n.profileSceneLead(_slot)
        : l10n.profileSceneLeadWithCategory(_slot, category!);
    final slotAt = sentence.indexOf(_slot);
    final before = sentence.substring(0, slotAt);
    final after = sentence.substring(slotAt + _slot.length);
    // 큰 숫자 옆에 단위를 작게 붙인다.
    final number = '${feature.count}';
    final counted = l10n.profilePhotoCount(feature.count);
    final numberAt = counted.indexOf(number);
    final unitBefore = counted.substring(0, numberAt);
    final unitAfter = counted.substring(numberAt + number.length);
    const unitStyle = TextStyle(fontSize: 20, letterSpacing: 0);
    return Semantics(
      container: true,
      label: l10n.profileSceneLeadSemantics(
        feature.label,
        feature.count,
        percent,
      ),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text.rich(
              TextSpan(
                text: before,
                children: [
                  TextSpan(
                    text: feature.label,
                    style: const TextStyle(
                      color: DalmColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (after.isNotEmpty) TextSpan(text: after),
                ],
              ),
              style: DalmTypography.body.copyWith(
                fontSize: 14,
                height: 1.4,
                color: DalmColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 10,
              children: [
                Text.rich(
                  TextSpan(
                    style: const TextStyle(
                      fontSize: 42,
                      height: 1.1,
                      letterSpacing: -1,
                    ),
                    children: [
                      if (unitBefore.isNotEmpty)
                        TextSpan(text: unitBefore, style: unitStyle),
                      TextSpan(text: number),
                      if (unitAfter.isNotEmpty)
                        TextSpan(text: unitAfter, style: unitStyle),
                    ],
                  ),
                  style: DalmTypography.title.copyWith(
                    color: DalmColors.textPrimary,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    l10n.profileSceneShare(percent),
                    style: DalmTypography.caption.copyWith(
                      fontSize: 13,
                      color: DalmColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _GrowingBar(
              value: share,
              color: DalmProfileColors.pastelBlue,
              height: 8,
            ),
          ],
        ),
      ),
    );
  }
}

typedef _GridItem = ({MonthlyFeatureCount feature, Color color, double share});

class _Grid extends StatelessWidget {
  const _Grid({required this.items});

  final List<_GridItem> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // 좁거나 글씨가 크면 한 줄에 하나씩 둔다.
        final twoColumns =
            constraints.maxWidth >= 300 &&
            MediaQuery.textScalerOf(context).scale(14) <= 14 * 1.3;
        const gap = 28.0;
        final width = twoColumns
            ? (constraints.maxWidth - gap) / 2
            : constraints.maxWidth;
        return Wrap(
          spacing: gap,
          runSpacing: 22,
          children: [
            for (final item in items)
              SizedBox(
                width: width,
                child: _Cell(item: item),
              ),
          ],
        );
      },
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.item});

  final _GridItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = DalmTypography.body.copyWith(
      fontSize: 14,
      height: 1.4,
      color: DalmColors.textPrimary,
    );
    return Semantics(
      container: true,
      label: l10n.profileSceneCellSemantics(
        item.feature.label,
        item.feature.count,
      ),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(item.feature.label, style: style)),
                const SizedBox(width: 8),
                Text(
                  l10n.profilePhotoCountCompact(item.feature.count),
                  style: style.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _GrowingBar(value: item.share, color: item.color, height: 6),
          ],
        ),
      ),
    );
  }
}
