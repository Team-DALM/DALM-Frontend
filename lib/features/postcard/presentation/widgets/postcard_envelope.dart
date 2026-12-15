import 'dart:math' as math;

import 'package:dalm/core/formatters/dalm_date.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../domain/postcard_repository.dart';
import '../postcard_language.dart';
import '../postcard_providers.dart';

const _openingDuration = Duration(milliseconds: 360);
const _closingDuration = Duration(milliseconds: 260);
const _envelopeRadius = Radius.circular(6);
// 덮개 선이 내려오는 가장 깊은 곳. 왼쪽 글씨는 늘 이 아래에서 시작한다.
const _flapDepth = 40.0;
const _labelTop = 12.0;
// 꺼낸 엽서가 봉투 안쪽에서 나온 것처럼 보이도록 양옆을 조금 들인다.
const _paperInsets = EdgeInsets.symmetric(horizontal: 10);

/// 주고받은 엽서 한 장. 얇은 선으로 그린 봉투를 누르면 위로 엽서가 나온다.
class PostcardEnvelope extends StatefulWidget {
  const PostcardEnvelope({
    super.key,
    required this.message,
    required this.expanded,
    required this.onTap,
  });

  final PostcardMessage message;
  final bool expanded;
  final VoidCallback onTap;

  @override
  State<PostcardEnvelope> createState() => _PostcardEnvelopeState();
}

class _PostcardEnvelopeState extends State<PostcardEnvelope>
    with SingleTickerProviderStateMixin {
  late final _opening = AnimationController(
    vsync: this,
    duration: _openingDuration,
    reverseDuration: _closingDuration,
    value: widget.expanded ? 1 : 0,
  );

  @override
  void didUpdateWidget(covariant PostcardEnvelope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expanded == widget.expanded) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _opening.value = widget.expanded ? 1 : 0;
    } else if (widget.expanded) {
      _opening.forward();
    } else {
      _opening.reverse();
    }
  }

  @override
  void dispose() {
    _opening.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final postcard = widget.message.postcard;
    final received = widget.message.folder == PostcardFolder.received;
    final when = postcard.sentAt.toLocal();
    final localizations = MaterialLocalizations.of(context);
    final date = when.year == DateTime.now().year
        ? dalmMonthDay(when)
        : dalmYearMonthDay(when);
    final time = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(when),
      alwaysUse24HourFormat: true,
    );
    return AnimatedBuilder(
      animation: _opening,
      child: _EnvelopeLabel(
        received: received,
        expanded: widget.expanded,
        date: '$date · $time',
        onTap: widget.onTap,
      ),
      builder: (context, label) {
        // 덮개 선이 먼저 펴지고, 이어서 엽서가 올라온다.
        final flap = const Interval(
          0,
          0.4,
          curve: Curves.easeInOut,
        ).transform(_opening.value);
        final open = const Interval(
          0.25,
          1,
          curve: Curves.easeOutCubic,
        ).transform(_opening.value);
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (open > 0)
                ExcludeSemantics(
                  excluding: !widget.expanded,
                  child: IgnorePointer(
                    ignoring: !widget.expanded,
                    child: ClipRect(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        heightFactor: open,
                        child: Padding(
                          padding: _paperInsets,
                          child: _LetterPaper(postcard: postcard),
                        ),
                      ),
                    ),
                  ),
                ),
              CustomPaint(
                painter: _EnvelopePainter(received: received, flap: flap),
                child: label,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EnvelopeLabel extends StatelessWidget {
  const _EnvelopeLabel({
    required this.received,
    required this.expanded,
    required this.date,
    required this.onTap,
  });

  final bool received;
  final bool expanded;
  final String date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final direction = received
        ? l10n.commonReceivedPostcard
        : l10n.commonSentPostcard;
    final action = expanded ? l10n.commonClose : l10n.postcardEnvelopeOpen;
    return Semantics(
      button: true,
      expanded: expanded,
      label: '$direction, $date',
      hint: action,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: const BorderRadius.all(_envelopeRadius),
          onTap: onTap,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxWidth / 3.2).clamp(96.0, 132.0),
                ),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, _labelTop, 8, 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Padding(
                            // 글씨를 키워도 덮개 선이 글씨를 가로지르지 않게 한다.
                            padding: const EdgeInsets.only(
                              top: _flapDepth + 4 - _labelTop,
                              bottom: 8,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  direction,
                                  style: DalmTypography.bodyBold.copyWith(
                                    fontSize: 15,
                                    color: DalmColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  date,
                                  style: DalmTypography.caption.copyWith(
                                    fontSize: 13,
                                    color: DalmColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: CustomPaint(
                                painter: const _PostmarkPainter(),
                                size: const Size(44, 24),
                              ),
                            ),
                            // 봉투 전체가 눌리지만, 글자 줄도 44 높이를 둔다.
                            ConstrainedBox(
                              constraints: const BoxConstraints(
                                minHeight: 44,
                                minWidth: 44,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                child: Align(
                                  widthFactor: 1,
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    action,
                                    style: DalmTypography.body.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: DalmColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// 꺼낸 엽서 종이. 번역이 있으면 번역을 먼저 보여 주고, 아래 한 줄에서 원문과 바꿔 본다.
class _LetterPaper extends StatefulWidget {
  const _LetterPaper({required this.postcard});

  final Postcard postcard;

  @override
  State<_LetterPaper> createState() => _LetterPaperState();
}

class _LetterPaperState extends State<_LetterPaper> {
  bool _showOriginal = false;

  @override
  Widget build(BuildContext context) {
    final postcard = widget.postcard;
    final translated = postcard.isTranslated;
    final content = translated && !_showOriginal
        ? postcard.translatedContent!
        : postcard.content;
    final style = DalmTypography.postcardBody.copyWith(
      color: DalmColors.textInk,
      height: 1.48,
    );
    final footer = _footer(context, postcard);
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: DalmColors.surfaceMuted,
        border: Border(
          top: BorderSide(color: DalmColors.border),
          left: BorderSide(color: DalmColors.border),
          right: BorderSide(color: DalmColors.border),
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 72),
        child: Padding(
          padding: EdgeInsets.fromLTRB(14, 12, 14, footer == null ? 16 : 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomPaint(
                painter: _LetterRulePainter(
                  MediaQuery.textScalerOf(context).scale(style.fontSize!) *
                      style.height!,
                ),
                child: SelectableText(content, style: style),
              ),
              ?footer,
            ],
          ),
        ),
      ),
    );
  }

  /// 번역 상태 한 줄. 번역이 필요 없는 엽서(보낸 엽서, 같은 언어)에는 없다.
  Widget? _footer(BuildContext context, Postcard postcard) {
    final l10n = context.l10n;
    final style = DalmTypography.caption.copyWith(
      color: DalmColors.textSecondary,
    );
    final String note;
    String? action;
    switch (postcard.translationStatus) {
      case PostcardTranslationStatus.notNeeded:
        return null;
      case PostcardTranslationStatus.pending:
        note = l10n.postcardTranslating;
      case PostcardTranslationStatus.failed:
        note = l10n.postcardTranslationFailed;
      case PostcardTranslationStatus.completed:
        if (!postcard.isTranslated) return null;
        final language = postcardLanguageName(l10n, postcard.sourceLanguage);
        note = _showOriginal
            ? l10n.postcardOriginal
            : language == null
            ? l10n.postcardTranslated
            : l10n.postcardTranslatedFrom(language);
        action = _showOriginal
            ? l10n.postcardShowTranslation
            : l10n.postcardShowOriginal;
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: ConstrainedBox(
        // 바꿔 보기 글자는 작아도 누르는 자리는 44 높이를 둔다.
        constraints: const BoxConstraints(minHeight: 44),
        // 상태는 왼쪽, 바꿔 보기는 오른쪽 끝에 둔다. 글씨를 키우면 왼쪽 글만 줄을 바꾼다.
        child: Row(
          children: [
            Expanded(child: Text(note, style: style)),
            if (action != null) ...[
              const SizedBox(width: 12),
              Semantics(
                button: true,
                excludeSemantics: true,
                label: action,
                onTap: _toggle,
                child: InkWell(
                  onTap: _toggle,
                  borderRadius: BorderRadius.circular(4),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: 44,
                      minWidth: 44,
                    ),
                    child: Align(
                      widthFactor: 1,
                      alignment: Alignment.centerRight,
                      child: Text(
                        action,
                        style: style.copyWith(
                          color: DalmColors.textWarm,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _toggle() => setState(() => _showOriginal = !_showOriginal);
}

class _LetterRulePainter extends CustomPainter {
  const _LetterRulePainter(this.lineHeight);

  final double lineHeight;

  @override
  void paint(Canvas canvas, Size size) {
    if (lineHeight <= 0) return;
    final rule = Paint()
      ..color = DalmColors.border
      ..strokeWidth = 0.7;
    for (var y = lineHeight; y <= size.height; y += lineHeight) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), rule);
    }
  }

  @override
  bool shouldRepaint(_LetterRulePainter oldDelegate) =>
      lineHeight != oldDelegate.lineHeight;
}

/// 바탕색 종이에 얇은 테두리와 덮개 선만 긋는 봉투.
///
/// 받은 엽서는 조금 밝은 종이, 보낸 엽서는 화면 바탕과 같은 종이를 쓴다.
/// 열리면 덮개 선이 펴진다.
class _EnvelopePainter extends CustomPainter {
  const _EnvelopePainter({required this.received, required this.flap});

  final bool received;
  final double flap;

  @override
  void paint(Canvas canvas, Size size) {
    final shape = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(0.5),
      _envelopeRadius,
    );
    canvas.drawRRect(
      shape,
      Paint()
        ..color = received ? DalmColors.surfaceMuted : DalmColors.background,
    );

    final line = Paint()
      ..color = DalmColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final depth = math.min(size.height * 0.4, _flapDepth) * (1 - flap);
    canvas.drawPath(
      Path()
        ..moveTo(0.5, 0.5)
        ..lineTo(size.width / 2, depth + 0.5)
        ..lineTo(size.width - 0.5, 0.5),
      line,
    );
    canvas.drawRRect(shape, line);
  }

  @override
  bool shouldRepaint(_EnvelopePainter oldDelegate) =>
      received != oldDelegate.received || flap != oldDelegate.flap;
}

/// 봉투 오른쪽 위의 옅은 소인. 테두리와 같은 색의 선만 쓴다.
class _PostmarkPainter extends CustomPainter {
  const _PostmarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = DalmColors.warmBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final radius = size.height / 2 - 1;
    final center = Offset(size.width - radius - 1, size.height / 2);
    canvas.drawCircle(center, radius, paint);
    for (final dy in [-3.0, 3.0]) {
      canvas.drawLine(
        Offset(0, center.dy + dy),
        Offset(center.dx - radius - 3, center.dy + dy),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_PostmarkPainter oldDelegate) => false;
}
