import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../domain/postcard_repository.dart';
import '../postcard_providers.dart';

const _receivedInk = Color(0xFFA54934);
const _sentInk = Color(0xFF465D86);
const _sentPaper = Color(0xFFEFE2C4);
const _receivedFlap = Color(0xFFF2EBDB);
const _sentFlap = Color(0xFFE3D1AA);
const _seam = Color(0xFFD9CCB2);
const _openingDuration = Duration(milliseconds: 420);
const _closingDuration = Duration(milliseconds: 300);
const _envelopeInsets = EdgeInsets.only(left: 38, right: 12);
const _paperInsets = EdgeInsets.only(left: 42, right: 16);

class PostcardEnvelope extends StatefulWidget {
  const PostcardEnvelope({
    super.key,
    required this.message,
    required this.expanded,
    required this.hasPrevious,
    required this.hasNext,
    required this.onTap,
  });

  final PostcardMessage message;
  final bool expanded;
  final bool hasPrevious;
  final bool hasNext;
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
    final ink = received ? _receivedInk : _sentInk;
    final when = postcard.sentAt.toLocal();
    final localizations = MaterialLocalizations.of(context);
    final date = when.year == DateTime.now().year
        ? '${when.month}월 ${when.day}일'
        : '${when.year}년 ${when.month}월 ${when.day}일';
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
        final flap = const Interval(
          0,
          0.46,
          curve: Curves.easeInOut,
        ).transform(_opening.value);
        final rise = const Interval(
          0.20,
          1,
          curve: Curves.easeOutCubic,
        ).transform(_opening.value);
        return CustomPaint(
          painter: _TimelinePainter(
            ink: ink,
            hasPrevious: widget.hasPrevious,
            hasNext: widget.hasNext,
          ),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (rise > 0)
                  ExcludeSemantics(
                    excluding: !widget.expanded,
                    child: IgnorePointer(
                      ignoring: !widget.expanded,
                      child: ClipRect(
                        child: Align(
                          alignment: Alignment.topCenter,
                          heightFactor: rise,
                          child: FractionalTranslation(
                            translation: Offset(0, 0.12 * (1 - rise)),
                            child: Padding(
                              padding: _paperInsets,
                              child: _LetterPaper(content: postcard.content),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: _envelopeInsets,
                  child: CustomPaint(
                    painter: _EnvelopePainter(
                      received: received,
                      flap: flap,
                      rise: rise,
                    ),
                    child: label,
                  ),
                ),
              ],
            ),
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
    final ink = received ? _receivedInk : _sentInk;
    final direction = received ? '받은 엽서' : '보낸 엽서';
    final action = expanded ? '닫기' : '엽서 열기';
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
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxWidth / 3.1).clamp(94.0, 150.0),
                ),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(15, 12, 13, 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                direction,
                                style: DalmTypography.bodyBold.copyWith(
                                  color: ink,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                date,
                                style: DalmTypography.caption.copyWith(
                                  color: DalmColors.textInk,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              CustomPaint(
                                painter: _PostmarkPainter(ink),
                                size: const Size(49, 28),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                action,
                                textAlign: TextAlign.end,
                                style: DalmTypography.caption.copyWith(
                                  color: ink,
                                ),
                              ),
                            ],
                          ),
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

class _LetterPaper extends StatelessWidget {
  const _LetterPaper({required this.content});

  final String content;

  @override
  Widget build(BuildContext context) {
    final style = DalmTypography.postcardBody.copyWith(
      color: DalmColors.textInk,
      height: 1.48,
    );
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: DalmColors.surfaceMuted,
        border: Border.fromBorderSide(BorderSide(color: DalmColors.warmBorder)),
        borderRadius: BorderRadius.vertical(top: Radius.circular(6)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 72),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          child: SizedBox(
            width: double.infinity,
            child: CustomPaint(
              painter: _LetterRulePainter(
                MediaQuery.textScalerOf(context).scale(style.fontSize!) *
                    style.height!,
              ),
              child: SelectableText(content, style: style),
            ),
          ),
        ),
      ),
    );
  }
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

class _EnvelopePainter extends CustomPainter {
  const _EnvelopePainter({
    required this.received,
    required this.flap,
    required this.rise,
  });

  final bool received;
  final double flap;
  final double rise;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shape = RRect.fromRectAndRadius(rect, const Radius.circular(8));
    final paper = received ? DalmColors.surfaceMuted : _sentPaper;
    final fold = received ? _receivedFlap : _sentFlap;
    final depth = math.min(size.height * 0.42, 40.0);
    final flapTip = depth * math.cos(math.pi * flap);

    canvas.drawRRect(shape, Paint()..color = paper);
    canvas.save();
    canvas.clipRRect(shape);
    final seam = Paint()
      ..color = _seam
      ..strokeWidth = 0.8;
    final center = Offset(size.width / 2, depth * 0.65);
    canvas.drawLine(Offset(0, size.height), center, seam);
    canvas.drawLine(Offset(size.width, size.height), center, seam);
    if (flapTip >= 0) {
      canvas.drawPath(_flapPath(size.width, flapTip), Paint()..color = fold);
    }
    if (received) {
      for (var x = -12.0; x < size.width; x += 13) {
        final stripe = Path()
          ..moveTo(x, size.height)
          ..relativeLineTo(8, 0)
          ..relativeLineTo(4, -3)
          ..relativeLineTo(-8, 0)
          ..close();
        canvas.drawPath(
          stripe,
          Paint()..color = (x / 13).round().isEven ? _receivedInk : _sentInk,
        );
      }
    }
    canvas.restore();

    if (flapTip < 0 && rise < 0.8) {
      canvas.drawPath(
        _flapPath(size.width, flapTip),
        Paint()..color = fold.withValues(alpha: 1 - rise / 0.8),
      );
    }
    canvas.drawRRect(
      shape.deflate(0.5),
      Paint()
        ..color = _seam
        ..style = PaintingStyle.stroke,
    );
  }

  Path _flapPath(double width, double tip) => Path()
    ..moveTo(0, 0)
    ..lineTo(width / 2, tip)
    ..lineTo(width, 0)
    ..close();

  @override
  bool shouldRepaint(_EnvelopePainter oldDelegate) =>
      received != oldDelegate.received ||
      flap != oldDelegate.flap ||
      rise != oldDelegate.rise;
}

class _PostmarkPainter extends CustomPainter {
  const _PostmarkPainter(this.ink);

  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = ink.withValues(alpha: 0.68)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;
    final center = Offset(size.width - 13, size.height / 2);
    canvas.drawCircle(center, 11.5, paint);
    canvas.drawCircle(center, 9, paint);
    for (final dy in [-3.5, 0.0, 3.5]) {
      canvas.drawLine(
        Offset(4, center.dy + dy),
        Offset(center.dx - 13, center.dy + dy),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_PostmarkPainter oldDelegate) => ink != oldDelegate.ink;
}

class _TimelinePainter extends CustomPainter {
  const _TimelinePainter({
    required this.ink,
    required this.hasPrevious,
    required this.hasNext,
  });

  final Color ink;
  final bool hasPrevious;
  final bool hasNext;

  @override
  void paint(Canvas canvas, Size size) {
    final markerY = size.height - 50;
    final rule = Paint()
      ..color = _seam
      ..strokeWidth = 1.2;
    final start = hasPrevious ? 0.0 : markerY;
    final end = hasNext ? size.height : markerY;
    for (var y = start; y < end; y += 4) {
      canvas.drawLine(Offset(5, y), Offset(5, math.min(y + 2, end)), rule);
    }
    final marker = Offset(5, markerY);
    final markerPaint = Paint()..color = ink;
    if (!hasPrevious) {
      canvas.drawCircle(
        marker,
        6,
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke,
      );
    }
    canvas.drawCircle(marker, 3.6, markerPaint);
  }

  @override
  bool shouldRepaint(_TimelinePainter oldDelegate) =>
      ink != oldDelegate.ink ||
      hasPrevious != oldDelegate.hasPrevious ||
      hasNext != oldDelegate.hasNext;
}
