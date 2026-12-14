import 'package:flutter/material.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_button.dart';
import '../../../../core/widgets/dalm_sheet.dart';
import '../../domain/entities/match_detail.dart';

class MatchPostcardAction extends StatelessWidget {
  const MatchPostcardAction({
    super.key,
    required this.permission,
    required this.onWrite,
    this.onDark = false,
  });

  final PostcardPermission permission;
  final VoidCallback onWrite;

  /// 먹색 바탕 위에 둘 때: 밝은 버튼과 흰 글씨.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return switch (permission) {
      PostcardPermission.canSend => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '엽서 한 장을 건넬 차례예요.',
            textAlign: TextAlign.center,
            style: DalmTypography.caption.copyWith(
              color: onDark
                  ? DalmColors.textInverse.withValues(alpha: .6)
                  : DalmColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          DalmButton(
            label: '엽서 쓰기',
            onPressed: onWrite,
            variant: onDark
                ? DalmButtonVariant.light
                : DalmButtonVariant.primary,
          ),
        ],
      ),
      PostcardPermission.waitingForFirst => _StatusNotice(
        message: '상대의 첫 엽서를 기다리고 있어요',
        description: '사진을 먼저 남긴 상대가 엽서를 건넬 차례예요.',
        onDark: onDark,
      ),
      PostcardPermission.waitingForReply => _StatusNotice(
        message: '상대의 답장을 기다리고 있어요',
        description: '엽서를 건넸어요. 다음 엽서는 상대가 보낼 차례예요.',
        onDark: onDark,
      ),
      PostcardPermission.blocked => _StatusNotice(
        message: '지금은 엽서를 보낼 수 없어요',
        onDark: onDark,
      ),
    };
  }
}

class _StatusNotice extends StatelessWidget {
  const _StatusNotice({
    required this.message,
    this.description,
    this.onDark = false,
  });
  final String message;
  final String? description;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    if (onDark) {
      // 먹색 바탕에서는 줄 없이 가운데에 두 줄로.
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: DalmTypography.bodyBold.copyWith(
                fontSize: 15,
                color: DalmColors.textInverse,
              ),
            ),
            if (description case final text?) ...[
              const SizedBox(height: 4),
              Text(
                text,
                textAlign: TextAlign.center,
                style: DalmTypography.caption.copyWith(
                  fontSize: 13,
                  height: 1.5,
                  color: DalmColors.textInverse.withValues(alpha: .6),
                ),
              ),
            ],
          ],
        ),
      );
    }
    // 가운데 정렬 안내 대신 다른 줄과 같은 모양으로 둔다.
    return DalmSheetRow(
      title: message,
      description: description,
      trailing: null,
    );
  }
}
