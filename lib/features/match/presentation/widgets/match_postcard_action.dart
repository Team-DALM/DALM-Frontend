import 'package:dalm/l10n/l10n.dart';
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
    final l10n = context.l10n;
    return switch (permission) {
      PostcardPermission.canSend => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.matchPostcardYourTurn,
            textAlign: TextAlign.center,
            style: DalmTypography.caption.copyWith(
              color: onDark
                  ? DalmColors.textInverse.withValues(alpha: .6)
                  : DalmColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          DalmButton(
            label: l10n.commonWritePostcard,
            onPressed: onWrite,
            variant: onDark
                ? DalmButtonVariant.light
                : DalmButtonVariant.primary,
          ),
        ],
      ),
      PostcardPermission.waitingForFirst => _StatusNotice(
        message: l10n.matchPostcardWaitingFirstTitle,
        description: l10n.matchPostcardWaitingFirstDescription,
        onDark: onDark,
      ),
      PostcardPermission.waitingForReply => _StatusNotice(
        message: l10n.matchPostcardWaitingReplyTitle,
        description: l10n.matchPostcardWaitingReplyDescription,
        onDark: onDark,
      ),
      PostcardPermission.blocked => _StatusNotice(
        message: l10n.matchPostcardBlocked,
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
