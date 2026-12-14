import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

class ProfileNotificationTimeCard extends StatelessWidget {
  const ProfileNotificationTimeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: DalmColors.surfaceMuted,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 17, 16, 16),
        child: Column(
          children: [
            Row(
              children: [
                Text(
                  l10n.profileNotificationTimeRecordLabel,
                  style: DalmTypography.bodyBold.copyWith(
                    color: DalmColors.textPrimary,
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                Text(
                  l10n.profileNotificationTimeRecordValue,
                  style: DalmTypography.bodyBold.copyWith(
                    color: DalmColors.secondaryAction,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(height: 1, color: DalmColors.warmBorder),
            const SizedBox(height: 18),
            Row(
              children: [
                Text(
                  l10n.profileNotificationTimeQuietLabel,
                  style: DalmTypography.caption.copyWith(
                    color: DalmColors.textSecondary,
                    fontSize: 9,
                  ),
                ),
                const Spacer(),
                Text(
                  l10n.profileNotificationTimeQuietValue,
                  style: DalmTypography.caption.copyWith(
                    color: DalmColors.textWarm,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
