import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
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
    return DecoratedBox(
      decoration: BoxDecoration(
        color: DalmColors.surfaceMuted,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: DalmTypography.bodyBold.copyWith(
                color: DalmColors.textPrimary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 11),
            Text(
              description,
              style: DalmTypography.caption.copyWith(
                color: DalmColors.textSecondary,
                fontSize: 9,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 17),
            const Divider(height: 1, color: DalmColors.warmBorder),
            const SizedBox(height: 14),
            Text(
              helperText,
              style: DalmTypography.caption.copyWith(
                color: helperColor,
                fontSize: 9,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
