import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'postcard_paper.dart';
import 'postcard_seal.dart';

/// 봉투 그림의 기준 크기. 화면에는 늘리거나 줄여서 놓는다.
const postcardEnvelopeSize = Size(342, 236);

const _flapHeight = 142.0;
const _sealRect = Rect.fromLTWH(83, 41, 176, 176);
const _edgeColor = Color(0xF2FFFDF6);

// 덮개를 닫은 모양. 끝이 봉투 가운데까지 내려온다.
final _flapShape = Path()
  ..moveTo(0, 0)
  ..lineTo(342, 0)
  ..lineTo(190, 130)
  ..quadraticBezierTo(171, 146, 152, 130)
  ..close();

// 덮개를 위로 젖힌 모양과, 그 안쪽에 붙은 안감.
final _raisedFlapShape = Path()
  ..moveTo(0, 142)
  ..lineTo(342, 142)
  ..lineTo(190, 12)
  ..quadraticBezierTo(171, -4, 152, 12)
  ..close();
final _raisedLiningShape = Path()
  ..moveTo(15, 142)
  ..lineTo(327, 142)
  ..lineTo(186.5, 21)
  ..quadraticBezierTo(171, 8, 155.5, 21)
  ..close();

// 편지지를 받치는 앞주머니.
final _pocketShape = Path()
  ..moveTo(0, 0)
  ..lineTo(152, 108)
  ..quadraticBezierTo(171, 122, 190, 108)
  ..lineTo(342, 0)
  ..lineTo(342, 232)
  ..quadraticBezierTo(342, 236, 338, 236)
  ..lineTo(4, 236)
  ..quadraticBezierTo(0, 236, 0, 232)
  ..close();

/// 봉투의 뒤쪽. 안감과, 젖혀진 덮개의 안쪽이 보인다. 편지지는 이 위에 놓인다.
class PostcardEnvelopeBack extends StatelessWidget {
  const PostcardEnvelopeBack({
    super.key,
    this.flap = 0,
    this.seal,
    this.shadows = darkShadows,
  });

  /// 덮개가 열린 각도. 0이면 닫혔고 180이면 다 젖혀졌다.
  final double flap;

  /// 덮개 끝에 매달려 올라간 왁스. 봉하기 전 봉투에는 없다.
  final PostcardSeal? seal;
  final List<BoxShadow> shadows;

  /// 어두운 배경 위에 놓인 봉투의 그림자.
  static const darkShadows = [
    BoxShadow(color: Color(0x4D000000), blurRadius: 4, offset: Offset(0, 2)),
    BoxShadow(color: Color(0x5C000000), blurRadius: 44, offset: Offset(0, 24)),
  ];

  @override
  Widget build(BuildContext context) {
    final seal = this.seal;
    return SizedBox.fromSize(
      size: postcardEnvelopeSize,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: PostcardPaper.lining.decoration(
                borderRadius: BorderRadius.circular(4),
                boxShadow: shadows,
              ),
            ),
          ),
          if (flap > 90)
            Positioned(
              left: 0,
              right: 0,
              top: -_flapHeight,
              height: _flapHeight,
              child: Transform(
                alignment: Alignment.bottomCenter,
                transform: paperHinge(flap - 180),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    if (seal != null)
                      Positioned(
                        left: _sealRect.left,
                        top: _flapHeight - _sealRect.bottom,
                        width: _sealRect.width,
                        height: _sealRect.height,
                        child: Transform.flip(
                          flipY: true,
                          child: Image(
                            image: seal.blank,
                            excludeFromSemantics: true,
                            color: const Color(0xFFA8A8A8),
                            colorBlendMode: BlendMode.modulate,
                          ),
                        ),
                      ),
                    Positioned.fill(
                      child: _PaperShape(
                        shape: _raisedFlapShape,
                        paper: PostcardPaper.envelope,
                      ),
                    ),
                    Positioned.fill(
                      child: _PaperShape(
                        shape: _raisedLiningShape,
                        paper: PostcardPaper.lining,
                      ),
                    ),
                    Positioned.fill(
                      child: _PaperShape(
                        shape: _raisedFlapShape,
                        gradients: [
                          LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [.55, 1],
                            colors: [
                              paperShade.withValues(alpha: 0),
                              paperShade.withValues(alpha: .26),
                            ],
                          ),
                          // 막 넘어온 덮개는 안쪽에 빛이 덜 든다.
                          _flat(
                            const Color(0xFF2A2118),
                            .42 * (1 - (flap - 90) / 90),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 봉투의 앞쪽. 편지지를 받치는 주머니와, 아직 젖혀지지 않은 덮개와 봉인.
class PostcardEnvelopeFront extends StatelessWidget {
  const PostcardEnvelopeFront({
    super.key,
    this.flap = 0,
    this.seams = 1,
    this.wax,
    this.stain = 0,
  });

  final double flap;

  /// 주머니에 접힌 선을 얼마나 진하게 그릴지. 위에 글을 얹을 때는 0으로 둔다.
  final double seams;

  /// 덮개에 붙은 왁스.
  final PostcardWax? wax;

  /// 왁스가 붙어 있던 자리에 남는 자국의 진하기.
  final double stain;

  @override
  Widget build(BuildContext context) {
    final wax = this.wax;
    return SizedBox.fromSize(
      size: postcardEnvelopeSize,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _ShapeShadowPainter(
                _pocketShape,
                color: paperShade.withValues(alpha: .42),
                sigma: 2.5,
                offset: const Offset(0, -1),
              ),
              foregroundPainter: _PocketLinePainter(seams),
              child: _PaperShape(
                shape: _pocketShape,
                paper: PostcardPaper.envelope,
                alignment: const Alignment(.4, -.6),
                gradients: [
                  LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [.5, 1],
                    colors: [
                      paperShade.withValues(alpha: 0),
                      paperShade.withValues(alpha: .12),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (stain > 0 && wax != null)
            // 자국은 봉투에만 남고, 그 사이로 올라오는 편지지에는 묻지 않는다.
            Positioned.fill(
              child: ClipPath(
                clipper: _ShapeClipper(_pocketShape),
                child: Stack(
                  children: [
                    Positioned.fromRect(
                      rect: _sealRect,
                      child: Image(
                        image: wax.seal.stamped,
                        excludeFromSemantics: true,
                        color: Colors.black.withValues(alpha: stain),
                        colorBlendMode: BlendMode.srcIn,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (flap < 90) ...[
            if (wax != null && flap > 0) _castShadow(wax.seal),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: _flapHeight,
              child: Transform(
                alignment: Alignment.topCenter,
                transform: paperHinge(flap),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _ShapeShadowPainter(
                          _flapShape,
                          color: paperShade.withValues(alpha: .34),
                          sigma: 3,
                          offset: const Offset(0, 2),
                        ),
                        foregroundPainter: const _FlapLinePainter(),
                        child: _PaperShape(
                          shape: _flapShape,
                          paper: PostcardPaper.envelope,
                          alignment: const Alignment(-.2, .4),
                          gradients: [
                            LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: const [0, .34, 1],
                              colors: [
                                Colors.white.withValues(alpha: .34),
                                Colors.white.withValues(alpha: 0),
                                paperShade.withValues(alpha: .05),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (wax != null) ..._waxOnFlap(wax),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _waxOnFlap(PostcardWax wax) {
    final turn = Matrix4.rotationZ(wax.turn * math.pi / 180)
      ..scaleByDouble(wax.scale, wax.scale, 1, 1);
    // 덮개가 들릴수록 두꺼운 왁스의 아래쪽 옆면이 드러난다.
    final rim = math.min(5 * math.tan(flap * math.pi / 180), 16.0);
    return [
      if (flap > 0)
        Positioned.fromRect(
          rect: _sealRect.translate(0, rim),
          child: Transform(
            alignment: Alignment.center,
            transform: turn,
            child: Image(
              image: wax.seal.stamped,
              excludeFromSemantics: true,
              color: const Color(0xFF8C8C8C),
              colorBlendMode: BlendMode.modulate,
            ),
          ),
        ),
      if (wax.opacity > 0)
        Positioned.fromRect(
          rect: _sealRect,
          child: Transform(
            alignment: Alignment.center,
            transform: turn,
            child: Image(
              image: wax.stamped ? wax.seal.stamped : wax.seal.blank,
              excludeFromSemantics: true,
              gaplessPlayback: true,
              opacity: AlwaysStoppedAnimation(wax.opacity),
            ),
          ),
        ),
    ];
  }

  /// 덮개와 함께 들린 왁스가 봉투에 떨어뜨리는 그림자.
  Widget _castShadow(PostcardSeal seal) {
    final angle = flap * math.pi / 180;
    final reach = math.cos(angle) + .42 * math.sin(angle);
    final strength =
        (.34 - .20 * math.sin(angle)) *
        ((flap - 3) / 17).clamp(0.0, 1.0) *
        (1 - ((flap - 72) / 18).clamp(0.0, 1.0));
    if (strength <= 0) return const SizedBox.shrink();
    final sigma = (1.5 + 12 * math.sin(angle)) / 2;
    return Positioned.fromRect(
      rect: _sealRect,
      child: Transform.translate(
        offset: Offset(0, 129 * (reach - 1)),
        child: Transform.scale(
          scaleY: math.min(1, reach),
          child: ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
            child: Image(
              image: seal.stamped,
              excludeFromSemantics: true,
              color: Colors.black.withValues(alpha: strength),
              colorBlendMode: BlendMode.srcIn,
            ),
          ),
        ),
      ),
    );
  }
}

/// 덮개에 붙은 왁스의 한 순간.
@immutable
class PostcardWax {
  const PostcardWax(
    this.seal, {
    this.stamped = true,
    this.scale = 1,
    this.turn = 0,
    this.opacity = 1,
  });

  final PostcardSeal seal;
  final bool stamped;
  final double scale;

  /// 기운 각도.
  final double turn;
  final double opacity;
}

/// 왁스로 봉한 봉투 한 장. 움직이지 않는 곳에 놓는다.
class SealedPostcardEnvelope extends StatelessWidget {
  const SealedPostcardEnvelope({super.key, this.seal = PostcardSeal.basic});

  final PostcardSeal seal;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: postcardEnvelopeSize.aspectRatio,
    child: FittedBox(
      child: Stack(
        children: [
          const PostcardEnvelopeBack(),
          PostcardEnvelopeFront(wax: PostcardWax(seal)),
        ],
      ),
    ),
  );
}

Gradient _flat(Color color, double alpha) {
  final shade = color.withValues(alpha: alpha.clamp(0.0, 1.0));
  return LinearGradient(colors: [shade, shade]);
}

/// [shape]로 오린 종이. [paper]가 없으면 그늘만 얹는다.
class _PaperShape extends StatelessWidget {
  const _PaperShape({
    required this.shape,
    this.paper,
    this.alignment = Alignment.topLeft,
    this.gradients = const [],
  });

  final Path shape;
  final PostcardPaper? paper;
  final Alignment alignment;
  final List<Gradient> gradients;

  @override
  Widget build(BuildContext context) => ClipPath(
    clipper: _ShapeClipper(shape),
    child: Stack(
      fit: StackFit.expand,
      children: [
        if (paper case final paper?)
          DecoratedBox(decoration: paper.decoration(alignment: alignment)),
        for (final gradient in gradients)
          DecoratedBox(decoration: BoxDecoration(gradient: gradient)),
      ],
    ),
  );
}

class _ShapeClipper extends CustomClipper<Path> {
  const _ShapeClipper(this.shape);

  final Path shape;

  @override
  Path getClip(Size size) => shape;

  @override
  bool shouldReclip(_ShapeClipper oldClipper) => shape != oldClipper.shape;
}

class _ShapeShadowPainter extends CustomPainter {
  const _ShapeShadowPainter(
    this.shape, {
    required this.color,
    required this.sigma,
    required this.offset,
  });

  final Path shape;
  final Color color;
  final double sigma;
  final Offset offset;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    shape.shift(offset),
    Paint()
      ..color = color
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma),
  );

  @override
  bool shouldRepaint(_ShapeShadowPainter oldDelegate) =>
      shape != oldDelegate.shape ||
      color != oldDelegate.color ||
      sigma != oldDelegate.sigma ||
      offset != oldDelegate.offset;
}

/// 주머니의 접힌 선 두 줄과, 빛을 받는 위쪽 테두리.
class _PocketLinePainter extends CustomPainter {
  const _PocketLinePainter(this.seams);

  final double seams;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipPath(_pocketShape);
    if (seams > 0) {
      final dark = Paint()
        ..color = const Color(0xFF5C4828).withValues(alpha: .20 * seams)
        ..strokeWidth = 1.6;
      final light = Paint()
        ..color = Colors.white.withValues(alpha: .75 * seams)
        ..strokeWidth = 1.2;
      canvas
        ..drawLine(const Offset(4, 238), const Offset(150, 114), dark)
        ..drawLine(const Offset(338, 238), const Offset(192, 114), dark)
        ..drawLine(const Offset(4, 236), const Offset(149, 112.5), light)
        ..drawLine(const Offset(338, 236), const Offset(193, 112.5), light);
    }
    canvas.drawPath(
      Path()
        ..moveTo(0, .8)
        ..lineTo(152, 108.8)
        ..quadraticBezierTo(171, 122.8, 190, 108.8)
        ..lineTo(342, .8),
      Paint()
        ..color = _edgeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
  }

  @override
  bool shouldRepaint(_PocketLinePainter oldDelegate) =>
      seams != oldDelegate.seams;
}

class _FlapLinePainter extends CustomPainter {
  const _FlapLinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipPath(_flapShape)
      ..drawPath(
        Path()
          ..moveTo(0, 0)
          ..lineTo(152, 130)
          ..quadraticBezierTo(171, 146, 190, 130)
          ..lineTo(342, 0),
        Paint()
          ..color = _edgeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
  }

  @override
  bool shouldRepaint(_FlapLinePainter oldDelegate) => false;
}
