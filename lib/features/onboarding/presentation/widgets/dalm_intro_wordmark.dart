import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:flutter/material.dart';

/// 시작 화면의 로고 연출.
///
/// [progress] 0에서는 엇갈려 걸린 두 고리(둥근 D와 둥근 A)가 보이고,
/// 1에서는 홈 화면과 같은 `DALM` 글자 로고가 된다.
class DalmIntroWordmark extends StatelessWidget {
  const DalmIntroWordmark({
    super.key,
    required this.progress,
    this.color = DalmColors.textPrimary,
  });

  final double progress;
  final Color color;

  /// 글자 로고가 다 펼쳐졌을 때의 자리.
  static const size = Size(240, 96);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'DALM',
      image: true,
      child: CustomPaint(
        size: size,
        painter: _IntroWordmarkPainter(progress, color),
      ),
    );
  }
}

/// 엇갈린 두 고리가 풀리면서 작아지고, 그대로 펼쳐져 홈 화면의 `DALM` 로고가 된다.
///
/// 글자 모양은 홈 로고와 같은 Pretendard ExtraBold의 윤곽에서 가져왔다.
/// 고리는 크게 보일 때도 선 굵기를 글자 굵기 그대로 두어, 작아지며 글자가 될 때
/// 굵기가 바뀌지 않는다. L과 M은 A 뒤에서 옆으로 미끄러져 나오며 펼쳐진다.
/// 단위는 1/1000 em이고 y는 위쪽이 +다. 색은 한 가지만 쓴다.
class _IntroWordmarkPainter extends CustomPainter {
  const _IntroWordmarkPainter(this.progress, this.color);
  final double progress;
  final Color color;

  static const _fontSize = 44.0;
  static const _scale = _fontSize / 1000;

  /// 대문자 높이와 로고 전체의 가운데.
  static const _cap = 707.0;
  static const _midY = _cap / 2;
  static const _midX = 1666.0;

  /// 글자가 시작하는 x. 자간은 홈 로고와 같은 0.147em.
  static const _aX = 853.0;
  static const _lX = 1742.0;
  static const _mX = 2439.0;

  /// 다 펼쳐졌을 때 D와 A의 가운데.
  static const _dCenter = Offset(357.5, _midY);
  static const _aCenter = Offset(_aX + 371, _midY);

  /// A를 이루는 선의 가운데 반지름과 굵기, D 기둥의 굵기.
  static const _aRadius = 268.5;
  static const _aStroke = 170.0;
  static const _dStroke = 166.0;

  /// 처음 화면의 표식. 네이티브 스플래시 이미지와 같은 크기와 자리다.
  /// 글자를 이만큼 키우고, 두 고리의 가운데를 이만큼 띄워 서로 걸리게 한다.
  static const _markScale = 2.2;
  static const _markGap = 250.0;

  /// 표식의 왼쪽 고리에 처음부터 섞여 있는 D 모양의 비율(0은 동그라미, 1은 글자).
  static const _markD = 0.3;

  /// 표식의 오른쪽 고리: 위가 좁고 아래가 넓은 달걀 모양. 가운데 선의 반너비와
  /// 위아래로 좁아지고 넓어지는 정도.
  static const _eggWidth = 250.0;
  static const _eggTaper = 0.26;

  /// 두 고리가 엇갈리는 자리에 비워 두는 틈. 화면에서 보이는 크기 기준이다.
  static const _weave = 48.0;

  static final _dOuter = RRect.fromLTRBAndCorners(
    54,
    0,
    661,
    _cap,
    topRight: const Radius.elliptical(349, _midY),
    bottomRight: const Radius.elliptical(349, _midY),
  );
  static final _dInner = RRect.fromLTRBAndCorners(
    220,
    143,
    494,
    565,
    topRight: const Radius.elliptical(189, 211),
    bottomRight: const Radius.elliptical(189, 211),
  );

  static final _d = Path()
    ..fillType = PathFillType.evenOdd
    ..moveTo(312, 0)
    ..cubicTo(528, 0, 661, 133, 661, 354)
    ..cubicTo(661, 574, 528, 707, 312, 707)
    ..lineTo(54, 707)
    ..lineTo(54, 0)
    ..close()
    ..moveTo(220, 143)
    ..lineTo(220, 565)
    ..lineTo(305, 565)
    ..cubicTo(428, 565, 494, 507, 494, 354)
    ..cubicTo(494, 200, 428, 143, 307, 143)
    ..close();
  static final _a = Path()
    ..fillType = PathFillType.evenOdd
    ..addPolygon(const [
      Offset(200, 0),
      Offset(248, 151),
      Offset(494, 151),
      Offset(542, 0),
      Offset(721, 0),
      Offset(481, 707),
      Offset(261, 707),
      Offset(21, 0),
    ], true)
    ..addPolygon(const [
      Offset(288, 278),
      Offset(368, 532),
      Offset(374, 532),
      Offset(454, 278),
    ], true);
  static final _l = Path()
    ..addPolygon(const [
      Offset(54, 0),
      Offset(517, 0),
      Offset(517, 136),
      Offset(220, 136),
      Offset(220, 707),
      Offset(54, 707),
    ], true);
  static final _m = Path()
    ..addPolygon(const [
      Offset(54, 707),
      Offset(54, 0),
      Offset(216, 0),
      Offset(216, 441),
      Offset(222, 441),
      Offset(394, 4),
      Offset(499, 4),
      Offset(671, 439),
      Offset(677, 439),
      Offset(677, 0),
      Offset(839, 0),
      Offset(839, 707),
      Offset(633, 707),
      Offset(450, 262),
      Offset(442, 262),
      Offset(260, 707),
    ], true);

  double _at(double begin, double end, [Curve curve = Curves.easeInOutCubic]) =>
      Interval(begin, end, curve: curve).transform(progress);

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()..color = color;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(_scale, -_scale);
    canvas.translate(-_midX, -_midY);

    // L과 M은 A 뒤에서 오른쪽으로 미끄러져 나온다. 고리보다 먼저 그려 A에 가려진다.
    _slideOut(canvas, _l, _lX, from: _aX + 160, begin: .44, end: .80);
    _slideOut(canvas, _m, _mX, from: _lX + 40, begin: .52, end: .90);

    // 엇갈린 고리 → 풀리며 작아짐 → DA 순서로 이어진다.
    final settle = _at(.10, .56);
    final unfold = _at(.30, .66);
    final scale = lerpDouble(_markScale, 1, settle)!;
    const reach = _markGap / 2 * _markScale;
    final d = _Ring(
      at: Offset.lerp(const Offset(_midX - reach, _midY), _dCenter, settle)!,
      scale: scale,
      shape: lerpDouble(_markD, 1, unfold)!,
    );
    final a = _Ring(
      at: Offset.lerp(const Offset(_midX + reach, _midY), _aCenter, settle)!,
      scale: scale,
      shape: unfold,
    );
    // 틈은 고리가 움직이기 시작하면 바로 메워, 지나가는 동안 끊겨 보이지 않게 한다.
    final weave = _weave * (1 - _at(.10, .22, Curves.easeOut));
    if (weave <= 0) {
      _paintD(canvas, ink, d);
      _paintA(canvas, ink, a);
    } else {
      final erase = Paint()..blendMode = BlendMode.clear;
      canvas.saveLayer(null, Paint());
      _paintA(canvas, ink, a);
      // 위쪽에서는 D 고리가 A 고리 위를 지나고,
      canvas.save();
      canvas.clipRect(const Rect.fromLTRB(-1e5, _midY, 1e5, 1e5));
      _paintD(canvas, erase, d, spread: weave / scale);
      canvas.restore();
      _paintD(canvas, ink, d);
      // 아래쪽에서는 A 고리가 D 고리 위를 지난다.
      canvas.save();
      canvas.clipRect(const Rect.fromLTRB(-1e5, -1e5, 1e5, _midY));
      _paintA(canvas, erase, a, spread: weave / scale);
      _paintA(canvas, ink, a);
      canvas.restore();
      canvas.restore();
    }
    canvas.restore();
  }

  /// 글자 하나를 [from]에서 제자리 [x]까지 옮기며 서서히 드러낸다.
  void _slideOut(
    Canvas canvas,
    Path letter,
    double x, {
    required double from,
    required double begin,
    required double end,
  }) {
    final move = _at(begin, end, Curves.easeOutCubic);
    if (move <= 0) return;
    final fade = _at(begin, begin + (end - begin) * .5, Curves.easeOut);
    canvas.save();
    canvas.translate(lerpDouble(from, x, move)!, 0);
    canvas.drawPath(
      letter,
      Paint()..color = color.withValues(alpha: color.a * fade),
    );
    canvas.restore();
  }

  /// 왼쪽 고리: 왼편이 곧게 서면서 D가 된다.
  ///
  /// [spread]만큼 선을 안팎으로 넓혀 그리면 엇갈리는 자리의 틈이 된다.
  void _paintD(Canvas canvas, Paint paint, _Ring ring, {double spread = 0}) {
    canvas.save();
    canvas.translate(ring.at.dx, ring.at.dy);
    canvas.scale(ring.scale);
    canvas.translate(-_dCenter.dx, -_dCenter.dy);
    if (ring.shape >= 1 && ring.scale <= 1 && spread == 0) {
      canvas.drawPath(_d, paint);
    } else {
      RRect circle(double radius) => RRect.fromRectAndRadius(
        Rect.fromCircle(center: _dCenter, radius: radius),
        Radius.circular(radius),
      );
      // 키운 만큼 선을 가늘게 그려, 화면에서는 늘 글자 굵기로 보이게 한다.
      final weight = 1 / ring.scale;
      final half = _dStroke * weight / 2;
      const centre = _midY - _dStroke / 2;
      final middle = RRect.lerp(_dOuter, _dInner, .5)!;
      final outer = RRect.lerp(
        circle(centre + half),
        RRect.lerp(middle, _dOuter, weight)!,
        ring.shape,
      )!;
      final inner = RRect.lerp(
        circle(centre - half),
        RRect.lerp(middle, _dInner, weight)!,
        ring.shape,
      )!;
      canvas.drawDRRect(outer.inflate(spread), inner.deflate(spread), paint);
    }
    canvas.restore();
  }

  /// 오른쪽 고리: 위가 모이고 아래가 벌어지면서 A가 된다.
  void _paintA(Canvas canvas, Paint paint, _Ring ring, {double spread = 0}) {
    // 마지막에는 글꼴의 윤곽 그대로 맞춘다.
    final exact = _at(.70, .80, Curves.easeOut);
    canvas.save();
    canvas.translate(ring.at.dx, ring.at.dy);
    canvas.scale(ring.scale);
    canvas.translate(-_aCenter.dx, -_aCenter.dy);
    if (exact < 1) {
      final open = _at(.40, .66);
      canvas.save();
      // 글자 높이 밖으로 나가는 꼭짓점과 발끝은 잘라 낸다.
      canvas.clipRect(
        Rect.fromLTRB(_aX - 500, -spread, _aX + 1250, _cap + spread),
      );
      canvas.save();
      canvas.translate(_aCenter.dx, _aCenter.dy);
      canvas.drawPath(
        _opening(ring.shape, open),
        Paint()
          ..color = paint.color
          ..blendMode = paint.blendMode
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = _aStroke / ring.scale + spread * 2,
      );
      canvas.restore();
      // 가로줄은 다리가 자리를 잡은 뒤 왼쪽 다리에서 건너간다.
      final bar = _at(.60, .72, Curves.easeOut);
      if (bar > 0 && spread == 0) {
        canvas.drawRect(
          Rect.fromLTRB(
            _aCenter.dx - 131,
            151,
            _aCenter.dx - 131 + 262 * bar,
            278,
          ),
          paint,
        );
      }
      canvas.restore();
    }
    if (exact > 0 && spread == 0) {
      canvas.translate(_aX, 0);
      canvas.drawPath(
        _a,
        Paint()..color = paint.color.withValues(alpha: paint.color.a * exact),
      );
    }
    canvas.restore();
  }

  /// 달걀 모양에서 Λ까지. 두 모양의 같은 방향 점을 [shape]만큼 섞고,
  /// 아래쪽을 [open]만큼 열어 둔다. 가운데가 원점이다.
  Path _opening(double shape, double open) {
    const left = Offset(-261, -_midY);
    const top = Offset(0, 442.5);
    const right = Offset(261, -_midY);
    double cross(Offset a, Offset b) => a.dx * b.dy - a.dy * b.dx;
    double triangle(double angle) {
      final direction = Offset(math.cos(angle), math.sin(angle));
      var nearest = double.infinity;
      for (final (from, to) in const [
        (right, top),
        (top, left),
        (left, right),
      ]) {
        final edge = to - from;
        final denominator = cross(direction, edge);
        if (denominator.abs() < 1e-9) continue;
        final distance = cross(from, edge) / denominator;
        final along = cross(from, direction) / denominator;
        if (distance > 0 && along > -1e-6 && along < 1 + 1e-6) {
          nearest = math.min(nearest, distance);
        }
      }
      return nearest.isFinite ? nearest : _aRadius;
    }

    // 달걀에 가까울 때는 삼각형의 모서리를 둥글려 섞어, 중간 모양이 울퉁불퉁하지 않게 한다.
    final soften = (1 - shape) * .16;
    double rounded(double angle) {
      if (soften < 1e-4) return triangle(angle);
      var sum = 0.0;
      var weights = 0.0;
      for (var k = -4; k <= 4; k++) {
        final weight = 5.0 - k.abs();
        sum += weight * triangle(angle + k * soften);
        weights += weight;
      }
      return sum / weights;
    }

    Offset egg(double angle) => Offset(
      _eggWidth * (1 - _eggTaper * math.sin(angle)) * math.cos(angle),
      _aRadius * math.sin(angle),
    );

    final gap = (math.atan2(right.dy, right.dx) + math.pi / 2) * open;
    final start = -math.pi / 2 + gap;
    final sweep = 2 * math.pi - 2 * gap;
    const steps = 96;
    final points = [
      for (var i = 0; i <= steps; i++)
        () {
          final angle = start + sweep * i / steps;
          final direction = Offset(math.cos(angle), math.sin(angle));
          return Offset.lerp(egg(angle), direction * rounded(angle), shape)!;
        }(),
    ];
    if (open <= 0) return Path()..addPolygon(points, true);
    // 다리 끝이 바닥 선에서 반듯하게 잘리도록 조금 더 내려 긋는다.
    final extra =
        200 * Curves.easeIn.transform(((open - .8) / .2).clamp(0.0, 1.0));
    if (extra > 0) {
      Offset beyond(Offset end, Offset before) {
        final delta = end - before;
        return end + delta / delta.distance * extra;
      }

      points.insert(0, beyond(points[0], points[1]));
      points.add(beyond(points.last, points[points.length - 2]));
    }
    return Path()..addPolygon(points, false);
  }

  @override
  bool shouldRepaint(_IntroWordmarkPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

/// 고리 하나가 지금 있는 자리, 크기, 글자에 가까운 정도.
class _Ring {
  const _Ring({required this.at, required this.scale, required this.shape});
  final Offset at;
  final double scale;
  final double shape;
}
