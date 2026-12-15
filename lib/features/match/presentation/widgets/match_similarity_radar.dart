import 'dart:math' as math;

import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';

/// 닮은 정도 한 항목: 이름, 색, 0~1 점수(서버가 주지 않았으면 null).
typedef MatchSimilarityScore = ({String label, Color color, double? score});

/// 닮은 정도를 꼭짓점마다 한 항목씩 놓은 다각형 그래프로 보여 준다.
///
/// 첫 항목이 맨 위에 오고 시계 방향으로 이어진다. 점수가 없는 항목은
/// 가운데로 모으고, 점을 찍지 않고, 숫자 자리에 '–'를 쓴다.
class MatchSimilarityRadar extends StatelessWidget {
  const MatchSimilarityRadar({
    super.key,
    required this.scores,
    this.onDark = false,
    this.maxRadius = 106,
  }) : assert(scores.length >= 3, '꼭짓점이 셋 이상이어야 다각형이 됩니다.');

  final List<MatchSimilarityScore> scores;

  /// 먹색 바탕 위에 그릴 때: 선과 글씨를 흰색 계열로 바꾼다.
  final bool onDark;

  /// 그래프 반지름의 상한. 화면이 좁으면 이보다 작아진다.
  final double maxRadius;

  static const double _labelGap = 10;
  static const double _sideLabelSpace = 72;

  /// 반지름이 [radius]일 때 위아래 이름표까지 포함한 그래프 높이.
  /// 화면에 맞춰 반지름을 고를 때 쓴다.
  static double heightFor(
    BuildContext context,
    double radius, {
    int count = 5,
  }) {
    var lowest = 0.0;
    for (var i = 0; i < count; i++) {
      lowest = math.max(
        lowest,
        math.sin(-math.pi / 2 + 2 * math.pi * i / count),
      );
    }
    return 2 * (_labelHeight(context) + _labelGap) + radius * (1 + lowest);
  }

  static double _labelHeight(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(13) * 18 / 13 +
      MediaQuery.textScalerOf(context).scale(16) * 21 / 16;

  static String percent(double? score) =>
      score == null ? '–' : '${(score * 100).round()}%';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final summary = [
      for (final s in scores)
        l10n.matchSimilaritySemanticsItem(s.label, percent(s.score)),
    ].join(', ');
    final labelHeight = _labelHeight(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      container: true,
      label: l10n.matchSimilaritySemanticsLabel(summary),
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final radius = ((width / 2 - _sideLabelSpace) / math.cos(_deg18))
                .clamp(56.0, maxRadius);
            final top = labelHeight + _labelGap;
            final center = Offset(width / 2, top + radius);
            final lowest = _vertex(center, radius, 2).dy;
            final height = lowest + _labelGap + labelHeight;
            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (context, progress, _) => SizedBox(
                width: width,
                height: height,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _RadarPainter(
                          scores: scores,
                          center: center,
                          radius: radius,
                          progress: progress,
                          onDark: onDark,
                        ),
                      ),
                    ),
                    for (var i = 0; i < scores.length; i++)
                      _label(i, center, radius),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  static const _deg18 = math.pi / 10;

  double _angle(int index) =>
      -math.pi / 2 + 2 * math.pi * index / scores.length;

  Offset _vertex(Offset center, double radius, int index) {
    final angle = _angle(index);
    return center + Offset(math.cos(angle), math.sin(angle)) * radius;
  }

  Widget _label(int index, Offset center, double radius) {
    final angle = _angle(index);
    final dx = math.cos(angle);
    final dy = math.sin(angle);
    final vertex = _vertex(center, radius, index);
    final item = scores[index];
    // 위·아래 꼭짓점은 가운데 맞춤, 양옆 꼭짓점은 바깥쪽으로 붙인다.
    final (Offset anchor, Offset shift, CrossAxisAlignment align) = dy < -.7
        ? (
            vertex - const Offset(0, _labelGap),
            const Offset(-.5, -1),
            CrossAxisAlignment.center,
          )
        : dy > .5
        ? (
            vertex + const Offset(0, _labelGap),
            const Offset(-.5, 0),
            CrossAxisAlignment.center,
          )
        : dx > 0
        ? (
            vertex + const Offset(_labelGap, 0),
            const Offset(0, -.5),
            CrossAxisAlignment.start,
          )
        : (
            vertex - const Offset(_labelGap, 0),
            const Offset(-1, -.5),
            CrossAxisAlignment.end,
          );
    return Positioned(
      left: anchor.dx,
      top: anchor.dy,
      child: FractionalTranslation(
        translation: shift,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: align,
          children: [
            Text(
              item.label,
              style: DalmTypography.body.copyWith(
                fontSize: 13,
                height: 18 / 13,
                color: onDark
                    ? DalmColors.textInverse.withValues(alpha: .6)
                    : DalmColors.textSecondary,
              ),
            ),
            Text(
              percent(item.score),
              style: DalmTypography.bodyBold.copyWith(
                fontSize: 16,
                height: 21 / 16,
                fontWeight: FontWeight.w700,
                color: onDark ? DalmColors.textInverse : DalmColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  _RadarPainter({
    required this.scores,
    required this.center,
    required this.radius,
    required this.progress,
    required this.onDark,
  });

  final List<MatchSimilarityScore> scores;
  final Offset center;
  final double radius;
  final double progress;
  final bool onDark;

  Offset _point(int index, double fraction) {
    final angle = -math.pi / 2 + 2 * math.pi * index / scores.length;
    return center +
        Offset(math.cos(angle), math.sin(angle)) * radius * fraction;
  }

  Path _polygon(double Function(int index) fraction) {
    final path = Path();
    for (var i = 0; i < scores.length; i++) {
      final point = _point(i, fraction(i));
      i == 0
          ? path.moveTo(point.dx, point.dy)
          : path.lineTo(point.dx, point.dy);
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final ink = onDark ? DalmColors.textInverse : DalmColors.textPrimary;
    final grid = Paint()
      ..style = PaintingStyle.stroke
      ..color = onDark
          ? DalmColors.textInverse.withValues(alpha: .14)
          : DalmColors.border
      ..strokeWidth = 1;
    for (var i = 0; i < scores.length; i++) {
      canvas.drawLine(center, _point(i, 1), grid);
    }
    for (final step in const [.25, .5, .75]) {
      canvas.drawPath(_polygon((_) => step), grid);
    }
    if (onDark) grid.color = DalmColors.textInverse.withValues(alpha: .24);
    canvas.drawPath(_polygon((_) => 1), grid..strokeWidth = 1.2);

    double value(int i) => (scores[i].score ?? 0).clamp(0.0, 1.0) * progress;
    final shape = _polygon(value);
    canvas.drawPath(
      shape,
      Paint()..color = ink.withValues(alpha: onDark ? .12 : .06),
    );
    canvas.drawPath(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = ink
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round,
    );

    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..color = onDark ? DalmColors.darkBackground : DalmColors.background
      ..strokeWidth = 2;
    for (var i = 0; i < scores.length; i++) {
      if (scores[i].score == null) continue;
      final point = _point(i, value(i));
      canvas.drawCircle(point, 4.5, Paint()..color = scores[i].color);
      canvas.drawCircle(point, 4.5, ring);
    }
  }

  @override
  bool shouldRepaint(_RadarPainter old) =>
      old.progress != progress ||
      old.radius != radius ||
      old.center != center ||
      old.onDark != onDark ||
      old.scores != scores;
}
