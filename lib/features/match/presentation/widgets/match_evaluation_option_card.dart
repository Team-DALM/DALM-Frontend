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
  unsure(apiValue: 'UNSURE', title: '잘 모르겠어요', description: '닮은 점을 판단하기 어려워요.'),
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
                        option.title,
                        style: DalmTypography.body.copyWith(
                          fontSize: 15,
                          color: DalmColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        option.description,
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
