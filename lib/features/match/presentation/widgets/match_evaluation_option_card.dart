import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:flutter/material.dart';

enum MatchEvaluationOption {
  verySimilar(
    apiValue: 'LIKE',
    title: '정말 닮았어요',
    description: '빛·구도·분위기가 모두 닮았어요.',
  ),
  somewhatSimilar(
    apiValue: 'SOMEWHAT_SIMILAR',
    title: '조금 닮았어요',
    description: '일부 특징은 비슷하게 느껴져요.',
  ),
  unsure(
    apiValue: 'UNSURE',
    title: '잘 모르겠어요',
    description: '닮은 점을 판단하기 어려워요.',
  ),
  notSimilar(
    apiValue: 'DISLIKE',
    title: '전혀 닮지 않았어요',
    description: '다음에는 이런 결과를 피하고 싶어요.',
  );

  const MatchEvaluationOption({
    required this.apiValue,
    required this.title,
    required this.description,
  });

  final String apiValue;
  final String title;
  final String description;
}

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
      child: Material(
        color: DalmColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: isSelected ? DalmColors.emotionalAccent : DalmColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                _SelectionIndicator(isSelected: isSelected),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        option.title,
                        style: DalmTypography.bodyBold.copyWith(
                          fontSize: 11,
                          color: DalmColors.textInk,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        option.description,
                        style: DalmTypography.caption.copyWith(
                          fontSize: 8,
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
        color: isSelected
            ? DalmColors.emotionalAccent
            : DalmColors.surfaceMuted,
        shape: BoxShape.circle,
        border: isSelected ? null : Border.all(color: DalmColors.warmBorder),
      ),
      child: isSelected
          ? const Icon(Icons.check_rounded, size: 14, color: DalmColors.textInk)
          : null,
    );
  }
}
