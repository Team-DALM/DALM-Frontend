import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/features/safety/presentation/widgets/safety_row.dart';
import 'package:flutter/material.dart';

/// 신고 사유 한 줄. 카드 없이 아래 줄로만 나눈다.
class ReportReasonTile extends StatelessWidget {
  const ReportReasonTile({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: SafetyRow(
        onTap: onTap,
        child: Row(
          children: [
            AnimatedContainer(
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
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: DalmTypography.body.copyWith(
                  fontSize: 15,
                  color: DalmColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
