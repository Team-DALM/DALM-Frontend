import 'package:dalm/l10n/l10n.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:flutter/material.dart';

class SafetyCategoryTabs extends StatelessWidget {
  const SafetyCategoryTabs({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.momentCount,
    required this.postcardCount,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final int momentCount;
  final int postcardCount;

  @override
  Widget build(BuildContext context) {
    // 글자를 크게 키우면 한 줄에 다 들어가지 않아 다음 줄로 넘긴다.
    return Wrap(
      spacing: 24,
      children: [
        _Tab(
          label: context.l10n.safetyHiddenTabMoments(momentCount),
          isSelected: selectedIndex == 0,
          onTap: () => onSelected(0),
        ),
        _Tab(
          label: context.l10n.safetyHiddenTabPostcards(postcardCount),
          isSelected: selectedIndex == 1,
          onTap: () => onSelected(1),
        ),
      ],
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected ? DalmColors.textPrimary : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Text(
              label,
              style: DalmTypography.bodyBold.copyWith(
                fontSize: 15,
                color: isSelected
                    ? DalmColors.textPrimary
                    : DalmColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
