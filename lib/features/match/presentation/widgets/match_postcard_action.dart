import 'dart:math' as math;

import 'package:dalm/core/widgets/dalm_word_text.dart';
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

  /// 보낼 수 없을 때의 안내 문구. 보낼 수 있으면 null.
  static ({String message, String? description})? _notice(
    AppLocalizations l10n,
    PostcardPermission permission,
  ) => switch (permission) {
    PostcardPermission.canSend => null,
    PostcardPermission.waitingForFirst => (
      message: l10n.matchPostcardWaitingFirstTitle,
      description: l10n.matchPostcardWaitingFirstDescription,
    ),
    PostcardPermission.waitingForReply => (
      message: l10n.matchPostcardWaitingReplyTitle,
      description: l10n.matchPostcardWaitingReplyDescription,
    ),
    PostcardPermission.blocked => (
      message: l10n.matchPostcardBlocked,
      description: null,
    ),
  };

  /// 먹색 바탕 안내가 차지하는 높이. 한 화면에 맞춰 사진 높이를 정할 때 쓴다.
  static double darkNoticeHeightFor(
    BuildContext context,
    PostcardPermission permission,
    double maxWidth,
  ) {
    final notice = _notice(context.l10n, permission);
    if (notice == null) return 0;
    double measure(String text, TextStyle style) {
      final painter = TextPainter(
        text: DalmWordText.span(text, style),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: math.max(0, maxWidth));
      final height = painter.height;
      painter.dispose();
      return height;
    }

    return _StatusNotice._darkPadding.vertical +
        measure(notice.message, _StatusNotice._darkMessageStyle) +
        (notice.description == null
            ? 0
            : _StatusNotice._darkGap +
                  measure(
                    notice.description!,
                    _StatusNotice._darkDescriptionStyle,
                  ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (_notice(l10n, permission) case final notice?) {
      return _StatusNotice(
        message: notice.message,
        description: notice.description,
        onDark: onDark,
      );
    }
    return Column(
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
          variant: onDark ? DalmButtonVariant.light : DalmButtonVariant.primary,
        ),
      ],
    );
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

  static const _darkPadding = EdgeInsets.symmetric(vertical: 8);
  static const _darkGap = 4.0;
  static final _darkMessageStyle = DalmTypography.bodyBold.copyWith(
    fontSize: 15,
    color: DalmColors.textInverse,
  );
  static final _darkDescriptionStyle = DalmTypography.caption.copyWith(
    fontSize: 13,
    height: 1.5,
    color: DalmColors.textInverse.withValues(alpha: .6),
  );

  @override
  Widget build(BuildContext context) {
    if (onDark) {
      // 먹색 바탕에서는 줄 없이 가운데에 두 줄로.
      return Padding(
        padding: _darkPadding,
        child: Column(
          children: [
            DalmWordText(
              message,
              textAlign: TextAlign.center,
              style: _darkMessageStyle,
            ),
            if (description case final text?) ...[
              const SizedBox(height: _darkGap),
              DalmWordText(
                text,
                textAlign: TextAlign.center,
                style: _darkDescriptionStyle,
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
