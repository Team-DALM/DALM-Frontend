import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

enum MatchEvaluationOption {
  verySimilar(apiValue: 'LIKE'),
  somewhatSimilar(apiValue: 'SOMEWHAT_SIMILAR'),
  unsure(apiValue: 'UNSURE'),
  notSimilar(apiValue: 'DISLIKE');

  const MatchEvaluationOption({required this.apiValue});

  final String apiValue;

  /// 화면 언어에 맞는 선택지 제목.
  String title(AppLocalizations l10n) => switch (this) {
    verySimilar => l10n.matchEvaluationOptionVerySimilarTitle,
    somewhatSimilar => l10n.matchEvaluationOptionSomewhatSimilarTitle,
    unsure => l10n.matchEvaluationOptionUnsureTitle,
    notSimilar => l10n.matchEvaluationOptionNotSimilarTitle,
  };

  /// 화면 언어에 맞는 선택지 설명.
  String description(AppLocalizations l10n) => switch (this) {
    verySimilar => l10n.matchEvaluationOptionVerySimilarDescription,
    somewhatSimilar => l10n.matchEvaluationOptionSomewhatSimilarDescription,
    unsure => l10n.matchEvaluationOptionUnsureDescription,
    notSimilar => l10n.matchEvaluationOptionNotSimilarDescription,
  };
}

/// 평가 선택지 한 줄. 카드 없이 아래 줄로만 나눈다(사진 신고의 사유 줄과 같은 모양).
class MatchEvaluationOptionCard extends StatelessWidget {
  const MatchEvaluationOptionCard({
    super.key,
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final MatchEvaluationOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: DalmColors.border)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              children: [
                _SelectionIndicator(isSelected: isSelected),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        option.title(context.l10n),
                        style: DalmTypography.body.copyWith(
                          fontSize: 15,
                          color: DalmColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        option.description(context.l10n),
                        style: DalmTypography.caption.copyWith(
                          height: 1.45,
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

class _SelectionIndicator extends StatelessWidget {
  const _SelectionIndicator({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: isSelected ? DalmColors.primaryAction : null,
        shape: BoxShape.circle,
        border: isSelected
            ? null
            : Border.all(color: DalmColors.warmBorder, width: 1.5),
      ),
      child: isSelected
          ? const Center(
              child: SizedBox.square(
                dimension: 6,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: DalmColors.textInverse,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            )
          : null,
    );
  }
}
