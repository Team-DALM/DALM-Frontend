import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/features/safety/presentation/widgets/safety_outline_button.dart';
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
    return SizedBox(
      width: double.infinity,
      height: 104,
      child: Material(
        color: DalmColors.surface,
        borderRadius: BorderRadius.circular(9),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 24,
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                      color: DalmColors.primaryAction,
                      shape: BoxShape.circle,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Image.asset('assets/icons/block_user.png'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 92),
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
                            '${user.blockedAt} 차단',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DalmTypography.caption.copyWith(
                              fontSize: 8,
                              color: DalmColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 18,
              bottom: 15,
              child: SafetyOutlineButton(
                label: '차단 해제',
                height: 30,
                onPressed: onUnblock,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
