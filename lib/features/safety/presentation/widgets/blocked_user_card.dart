import 'package:dalm/l10n/l10n.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/features/safety/presentation/widgets/safety_outline_button.dart';
import 'package:dalm/features/safety/presentation/widgets/safety_row.dart';
import 'package:flutter/material.dart';

class BlockedUserItem {
  const BlockedUserItem({
    required this.id,
    required this.name,
    required this.blockedAt,
  });

  final String id;
  final String name;
  final String blockedAt;
}

class BlockedUserCard extends StatelessWidget {
  const BlockedUserCard({
    super.key,
    required this.user,
    required this.onUnblock,
  });

  final BlockedUserItem user;
  final VoidCallback? onUnblock;

  @override
  Widget build(BuildContext context) {
    return SafetyRow(
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: DalmColors.primaryAction,
              shape: BoxShape.circle,
            ),
            child: Padding(
              padding: const EdgeInsets.all(7),
              child: Image.asset('assets/icons/block_user.png'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DalmTypography.body.copyWith(
                    fontSize: 15,
                    color: DalmColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.safetyBlockedUserBlockedAt(user.blockedAt),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DalmTypography.caption.copyWith(
                    color: DalmColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SafetyOutlineButton(
            label: context.l10n.safetyBlockedUserUnblock,
            onPressed: onUnblock,
          ),
        ],
      ),
    );
  }
}
