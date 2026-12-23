import 'dart:math' as math;

import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../domain/postcard_repository.dart';
import '../postcard_providers.dart';
import 'postcard_envelope.dart';
import 'postcard_letter.dart';
import 'postcard_paper.dart';

/// 대화에 놓인, 아직 봉인을 떼지 않은 엽서.
class SealedPostcardEntry extends StatelessWidget {
  const SealedPostcardEntry({
    super.key,
    required this.postcard,
    required this.onTap,
  });

  final Postcard postcard;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final date = postcardTimestamp(context, postcard.sentAt);
    return Semantics(
      button: true,
      label: '${l10n.commonReceivedPostcard}, $date',
      hint: l10n.postcardEnvelopeOpen,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _EntryHeading(
              label: l10n.commonReceivedPostcard,
              date: date,
              color: DalmColors.textInverse,
              dateColor: DalmColors.textInverse.withValues(alpha: .72),
            ),
            const SizedBox(height: 16),
            Center(
              child: FractionallySizedBox(
                widthFactor: 310 / 362,
                child: Transform.rotate(
                  angle: -math.pi / 180,
                  child: const SealedPostcardEnvelope(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 대화에 펼쳐 놓은 편지지 한 장.
class PostcardSheet extends StatelessWidget {
  const PostcardSheet({
    super.key,
    required this.message,
    this.turn = 0,
    this.onManage,
  });

  final PostcardMessage message;

  /// 손으로 놓은 듯 살짝 기울인 각도.
  final double turn;

  /// 받은 엽서의 더보기.
  final VoidCallback? onManage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final received = message.folder == PostcardFolder.received;
    final onManage = this.onManage;
    return Transform.rotate(
      angle: turn * math.pi / 180,
      child: DecoratedBox(
        decoration: PostcardPaper.letter.decoration(
          boxShadow: const [
            BoxShadow(
              color: Color(0x66000000),
              blurRadius: 2,
              offset: Offset(0, 1),
            ),
            BoxShadow(
              color: Color(0x4D000000),
              blurRadius: 30,
              offset: Offset(0, 16),
            ),
          ],
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.only(right: onManage == null ? 0 : 32),
                    child: _EntryHeading(
                      label: received
                          ? l10n.commonReceivedPostcard
                          : l10n.commonSentPostcard,
                      date: postcardTimestamp(context, message.postcard.sentAt),
                      color: DalmColors.textPrimary,
                      dateColor: paperCaption,
                    ),
                  ),
                  const SizedBox(height: 10),
                  PostcardMessageText(
                    postcard: message.postcard,
                    captionSize: 13,
                    style: postcardLetterStyle.copyWith(
                      fontSize: 17,
                      height: 1.82,
                    ),
                  ),
                ],
              ),
            ),
            if (onManage != null)
              Positioned(
                right: 6,
                top: 8,
                child: IconButton(
                  onPressed: onManage,
                  constraints: const BoxConstraints.tightFor(
                    width: 44,
                    height: 44,
                  ),
                  padding: EdgeInsets.zero,
                  icon: const Icon(CupertinoIcons.ellipsis),
                  color: paperCaption,
                  tooltip: l10n.commonMore,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EntryHeading extends StatelessWidget {
  const _EntryHeading({
    required this.label,
    required this.date,
    required this.color,
    required this.dateColor,
  });

  final String label;
  final String date;
  final Color color;
  final Color dateColor;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(
        label,
        style: DalmTypography.body.copyWith(
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
      Text(
        date,
        style: DalmTypography.body.copyWith(fontSize: 13, color: dateColor),
      ),
    ],
  );
}
