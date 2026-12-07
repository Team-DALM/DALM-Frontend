import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:flutter/material.dart';

class BlockedUsersInfoCard extends StatelessWidget {
  const BlockedUsersInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        color: DalmColors.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '차단을 해제하면 어떻게 되나요?',
            style: DalmTypography.bodyBold.copyWith(
              fontSize: 11,
              color: DalmColors.textInk,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            '앞으로 다시 매칭될 수 있지만 이전 사진과 엽서는 자동 복원되지 않아요.',
            style: DalmTypography.caption.copyWith(
              fontSize: 9,
              height: 1.6,
              color: DalmColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '차단 해제 사실은 상대방에게 알려지지 않아요.',
            style: DalmTypography.caption.copyWith(
              fontSize: 9,
              color: DalmColors.secondaryAction,
            ),
          ),
        ],
      ),
    );
  }
}
