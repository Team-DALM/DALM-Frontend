import 'package:flutter/material.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_button.dart';
import '../../domain/entities/match_detail.dart';

class MatchPostcardAction extends StatelessWidget {
  const MatchPostcardAction({
    super.key,
    required this.permission,
    required this.onWrite,
  });

  final PostcardPermission permission;
  final VoidCallback onWrite;

  @override
  Widget build(BuildContext context) {
    return switch (permission) {
      PostcardPermission.canSend => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            '엽서 한 장을 건넬 차례예요.',
            textAlign: TextAlign.center,
            style: DalmTypography.caption,
          ),
          const SizedBox(height: 12),
          DalmButton(label: '익명 엽서 보내기', onPressed: onWrite),
        ],
      ),
      PostcardPermission.waitingForFirst => const _StatusNotice(
        message: '상대의 첫 엽서를 기다리고 있어요',
        description: '사진을 먼저 남긴 상대가 엽서를 건넬 차례예요.',
      ),
      PostcardPermission.waitingForReply => const _StatusNotice(
        message: '상대의 답장을 기다리고 있어요',
        description: '엽서를 건넸어요. 다음 엽서는 상대가 보낼 차례예요.',
      ),
      PostcardPermission.blocked => const _StatusNotice(
        message: '지금은 엽서를 보낼 수 없어요',
      ),
    };
  }
}

class _StatusNotice extends StatelessWidget {
  const _StatusNotice({required this.message, this.description});
  final String message;
  final String? description;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: DalmColors.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(
            Icons.mark_email_unread_outlined,
            color: DalmColors.secondaryAction,
            size: 26,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: DalmTypography.bodyBold,
          ),
          if (description != null) ...[
            const SizedBox(height: 8),
            Text(
              description!,
              textAlign: TextAlign.center,
              style: DalmTypography.caption.copyWith(
                color: DalmColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
