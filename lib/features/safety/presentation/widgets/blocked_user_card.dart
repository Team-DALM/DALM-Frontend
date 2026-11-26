import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/features/safety/presentation/widgets/safety_outline_button.dart';
import 'package:flutter/material.dart';

class BlockedUserItem {
  const BlockedUserItem({
    required this.id,
    required this.name,
    required this.blockedAt,
    required this.source,
  });

  final String id;
  final String name;
  final String blockedAt;
  final String source;
}

class BlockedUserCard extends StatelessWidget {
  const BlockedUserCard({
    super.key,
    required this.user,
    required this.onUnblock,
  });

  final BlockedUserItem user;
  final VoidCallback onUnblock;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DalmColors.surface,
      borderRadius: BorderRadius.circular(9),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: DalmColors.primaryAction,
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                'assets/icons/block_user_outline.png',
                color: DalmColors.destructive,
                colorBlendMode: BlendMode.srcIn,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: DalmTypography.bodyBold.copyWith(
                      fontSize: 12,
                      color: DalmColors.textInk,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${user.blockedAt} · ${user.source}에서 차단',
                    style: DalmTypography.caption.copyWith(
                      fontSize: 8,
                      color: DalmColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            SafetyOutlineButton(label: '차단 해제', onPressed: onUnblock),
          ],
        ),
      ),
    );
  }
}
