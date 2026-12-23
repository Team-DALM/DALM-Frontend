import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_line.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_word_text.dart';
import 'package:flutter/material.dart';

class ProfilePrivacyInfoCard extends StatelessWidget {
  const ProfilePrivacyInfoCard({
    super.key,
    required this.title,
    required this.description,
    required this.helperText,
    this.helperColor = DalmColors.secondaryAction,
  });

  final String title;
  final String description;
  final String helperText;
  final Color helperColor;

  @override
  Widget build(BuildContext context) {
    // 카드로 감싸지 않고 아래 줄로만 나눈다.
    return DecoratedBox(
      decoration: const BoxDecoration(border: DalmLine.bottom),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: DalmTypography.body.copyWith(
                color: DalmColors.textPrimary,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 6),
            DalmWordText(
              description,
              style: DalmTypography.caption.copyWith(
                color: DalmColors.textSecondary,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 4),
            DalmWordText(
              helperText,
              style: DalmTypography.caption.copyWith(
                color: helperColor,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
