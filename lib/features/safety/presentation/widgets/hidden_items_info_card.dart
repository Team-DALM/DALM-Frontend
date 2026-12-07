import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:flutter/material.dart';

class HiddenItemsInfoCard extends StatelessWidget {
  const HiddenItemsInfoCard({super.key});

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
            '다시 표시하면 어떻게 되나요?',
            style: DalmTypography.bodyBold.copyWith(
              fontSize: 11,
              color: DalmColors.textInk,
            ),
          ),
          const SizedBox(height: 13),
          Text(
            '상대 사진과 서로의 결과가 발견 목록에 다시 나타나요.',
            style: DalmTypography.caption.copyWith(
              fontSize: 9,
              color: DalmColors.textSecondary,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            '상대방에게는 아무 알림도 전달되지 않아요.',
            style: DalmTypography.caption.copyWith(
              fontSize: 8,
              color: DalmColors.secondaryAction,
            ),
          ),
        ],
      ),
    );
  }
}
