import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'postcard_envelope.dart';
import 'postcard_paper.dart';
import 'postcard_seal.dart';

/// 봉투와 편지지를 화면 크기에 맞춰 놓을 자리.
///
/// 폭 402pt 화면을 기준으로 정한 값을 [unit]만큼 늘리거나 줄인다. 글자 크기는
/// 줄이지 않는다.
@immutable
class PostcardSceneLayout {
  PostcardSceneLayout({required this.size, required this.padding})
    : unit = (size.width / 402).clamp(.78, 1.12);

  final Size size;

  /// 상태 바와 홈 표시줄의 자리.
  final EdgeInsets padding;
  final double unit;

  static const _actionHeight = 56.0;

  /// 편지지를 다 펼쳤을 때 봉투의 배율. 화면 폭을 꽉 채운다.
  static const readingScale = 402 / 342;

  /// 편지를 쓰는 동안 봉투의 배율. 화면보다 넓어 아래에서 편지지를 받친다.
  static const writingScale = 1.49;

  /// 덮개 사이로 편지지가 가장 깊이 보이는 곳까지의 높이.
  static const _notch = 122.0;

  double get letterWidth => math.min(370 * unit, size.width - 24);
  double get letterTop => padding.top + 48;

  /// 접히는 쪽의 높이. 사진 두 장이 여기에 놓인다.
  double get photoHeight => 214 * unit;

  /// 키보드가 올라왔을 때 줄인 사진 쪽의 높이.
  double get compactPhotoHeight => 108 * unit;

  double get actionBottom => padding.bottom + 12;
  double get actionTop => size.height - actionBottom - _actionHeight;

  /// 닫힌 봉투의 위쪽 끝.
  double get closedTop => size.height * .483 - 118 * unit;
  double get closedBottom => closedTop + postcardEnvelopeSize.height * unit;

  /// 봉투에 든 편지지의 접힌 선.
  double get closedCrease => closedTop + 14 * unit;

  /// 읽는 동안 봉투의 위쪽 끝. 가운데 파인 곳이 아래 버튼에 닿지 않게 하고,
  /// 봉투 아래로 배경이 보이지 않게 한다.
  double get readingEnvelopeTop => math.max(
    actionTop - 19 - _notch * readingScale * unit,
    size.height + 2 - postcardEnvelopeSize.height * readingScale * unit,
  );
}

/// 봉투와 편지지의 한 순간.
@immutable
class PostcardPose {
  const PostcardPose({
    required this.envelopeTop,
    required this.crease,
    this.envelopeScale = 1,
    this.flap = 0,
    this.seams = 1,
    this.letterScale = 1,
    this.fold = 0,
    this.tilt = 0,
    this.sceneScale = 1,
    this.wax,
    this.stain = 0,
    this.crumbs = 0,
    this.letterVisible = true,
  });

  final double envelopeTop;
  final double envelopeScale;

  /// 덮개가 열린 각도. 0이면 닫혔고 180이면 다 젖혀졌다.
  final double flap;
  final double seams;

  /// 편지지가 접히는 선의 높이.
  final double crease;
  final double letterScale;

  /// 편지지가 펼쳐진 각도. 0이면 접혔고 180이면 다 펼쳤다.
  final double fold;

  /// 장면 전체가 기운 각도.
  final double tilt;
  final double sceneScale;
  final PostcardWax? wax;
  final double stain;

  /// 왁스 부스러기가 떨어지기 시작하고 지난 시간(초). 0이면 없다.
  final double crumbs;
  final bool letterVisible;
}

/// 봉인을 떼고, 편지지가 올라오며 펼쳐지기까지.
abstract final class PostcardOpening {
  static const duration = Duration(milliseconds: 3200);

  /// 봉인이 봉투에서 떨어지는 때.
  static const sealBreaksAt = .42;

  static PostcardPose poseAt(
    double progress,
    PostcardSceneLayout layout,
    PostcardSeal seal,
  ) {
    final t = progress * duration.inMilliseconds / 1000;
    final press = _span(t, 0, .10) * (1 - _span(t, .10, .24));
    final tug = _easeOut(_span(t, .12, .42));
    final snap = _easeOut(_span(t, sealBreaksAt, .60));
    final popped = _span(t, sealBreaksAt, .54);
    final slide = _easeInOut(_span(t, 1.26, 2.38));
    final lift = _easeInOut(_span(t, 1.18, 1.96));
    final settle = _easeInOut(_span(t, 1.84, 2.74));
    return PostcardPose(
      envelopeTop: _mix(layout.closedTop, layout.readingEnvelopeTop, slide),
      envelopeScale: _mix(1, PostcardSceneLayout.readingScale, slide),
      flap: 7 * tug + 27 * snap + 146 * _easeInOut(_span(t, .54, 1.46)),
      crease:
          _mix(
            layout.closedCrease,
            layout.letterTop + layout.photoHeight,
            settle,
          ) -
          92 * layout.unit * (lift - settle),
      letterScale: _mix(.849, 1, slide),
      fold: 180 * settle,
      tilt: -1.2 * (1 - _easeInOut(_span(t, 1.1, 2.1))),
      wax: PostcardWax(
        seal,
        scale: 1 - .035 * press + .02 * tug,
        turn: 2.2 * math.sin(tug * 9) * (1 - popped),
      ),
      stain: .042 * popped * (1 - _span(t, 2.1, 2.6)),
      crumbs: math.max(0, t - sealBreaksAt),
      letterVisible: t > 0,
    );
  }

  /// 봉투 아래 안내가 남아 있는 정도.
  static double captionAt(double progress) => 1 - _at(progress, .10, .42);

  /// 편지를 다 펼친 뒤 버튼과 번역 줄이 나타난 정도.
  static double controlsAt(double progress) =>
      _easeOut(_at(progress, 2.66, 3.14));

  static double _at(double progress, double from, double to) =>
      _span(progress * duration.inMilliseconds / 1000, from, to);
}

/// 다 쓴 편지지를 접어 봉투에 넣고 왁스로 봉하기까지.
abstract final class PostcardSealing {
  static const duration = Duration(milliseconds: 3600);

  /// 왁스에 도장을 누르는 때.
  static const stampsAt = 2.74;

  static PostcardPose poseAt(
    double progress,
    PostcardSceneLayout layout,
    PostcardSeal seal, {
    required double writingEnvelopeTop,
    required double writingEnvelopeScale,
    required double writingCrease,
  }) {
    final t = progress * duration.inMilliseconds / 1000;
    final closing = _easeInOut(_span(t, .14, .94));
    final back = _easeInOut(_span(t, .72, 1.68));
    final sink = _easeInOut(_span(t, .84, 1.66));
    final pour = _easeOut(_span(t, 2.20, 2.60));
    final hit = _span(t, stampsAt, 2.84);
    final set = _overshoot(_span(t, 2.84, 3.06));
    return PostcardPose(
      envelopeTop: _mix(writingEnvelopeTop, layout.closedTop, back),
      envelopeScale: _mix(writingEnvelopeScale, 1, back),
      flap: 180 - 180 * _easeInOut(_span(t, 1.54, 2.20)),
      seams: _span(t, .22, .70),
      crease:
          _mix(writingCrease, layout.closedCrease, sink) -
          80 * layout.unit * (closing - sink),
      letterScale: 1 - .10 * _easeInOut(_span(t, 0, .56)) - .051 * back,
      fold: 180 - 180 * closing,
      tilt: -1.2 * _easeInOut(_span(t, 1.0, 1.9)),
      sceneScale: 1 - .018 * hit * (1 - set),
      wax: hit > .5
          ? PostcardWax(seal, scale: .95 + .05 * set)
          : pour > 0
          ? PostcardWax(
              seal,
              stamped: false,
              scale: .12 + .84 * pour,
              opacity: math.min(1, pour * 4),
            )
          : null,
      letterVisible: t < 2.3,
    );
  }

  /// 쓰기 화면의 제목, 글자 수, 안내가 남아 있는 정도.
  static double writingAt(double progress) => 1 - _at(progress, 0, .22);

  /// 다 봉한 뒤 안내가 나타난 정도.
  static double sentAt(double progress) => _easeOut(_at(progress, 3.06, 3.50));

  static double _at(double progress, double from, double to) =>
      _span(progress * duration.inMilliseconds / 1000, from, to);
}

double _span(double t, double from, double to) =>
    ((t - from) / (to - from)).clamp(0.0, 1.0);
double _mix(double from, double to, double amount) =>
    from + (to - from) * amount;
double _easeInOut(double x) =>
    x < .5 ? 4 * x * x * x : 1 - math.pow(-2 * x + 2, 3) / 2;
double _easeOut(double x) => 1 - math.pow(1 - x, 3).toDouble();
double _overshoot(double x) =>
    1 + 2.4 * math.pow(x - 1, 3) + 1.4 * math.pow(x - 1, 2);

/// 봉투 뒤쪽, 편지지, 봉투 앞쪽을 차례로 겹친 장면. 화면 전체를 채운다.
///
/// [letter]는 다 펼쳤을 때 자리에 놓인 편지지다. 접히는 선의 원래 높이를
/// [letterCrease]로 받아, [pose]에 맞춰 옮기고 줄인다.
class PostcardScene extends StatelessWidget {
  const PostcardScene({
    super.key,
    required this.layout,
    required this.pose,
    required this.letter,
    required this.letterCrease,
    this.sealColor,
    this.onSealTap,
    this.sealLabel,
  });

  final PostcardSceneLayout layout;
  final PostcardPose pose;
  final Widget letter;
  final double letterCrease;
  final Color? sealColor;

  /// 봉투를 누르면 부른다. 없으면 누를 수 없다.
  final VoidCallback? onSealTap;
  final String? sealLabel;

  /// 움직이는 도중에 처음 나오는 그림이 늦게 뜨지 않도록 미리 읽어 둔다.
  static void precache(BuildContext context, PostcardSeal seal) {
    for (final image in [
      seal.stamped,
      seal.blank,
      for (final paper in PostcardPaper.values) paper.image,
    ]) {
      precacheImage(image, context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scale = pose.envelopeScale * layout.unit;
    final envelope = Rect.fromLTWH(
      (layout.size.width - postcardEnvelopeSize.width * scale) / 2,
      pose.envelopeTop,
      postcardEnvelopeSize.width * scale,
      postcardEnvelopeSize.height * scale,
    );
    Widget placed(Widget child) => Positioned(
      left: envelope.left,
      top: envelope.top,
      width: postcardEnvelopeSize.width,
      height: postcardEnvelopeSize.height,
      child: Transform.scale(
        scale: scale,
        alignment: Alignment.topLeft,
        child: child,
      ),
    );
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.rotationZ(pose.tilt * math.pi / 180)
        ..scaleByDouble(pose.sceneScale, pose.sceneScale, 1, 1),
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          placed(
            IgnorePointer(
              child: PostcardEnvelopeBack(
                flap: pose.flap,
                seal: pose.wax?.seal,
              ),
            ),
          ),
          Visibility(
            visible: pose.letterVisible,
            maintainState: true,
            child: ClipRect(
              // 봉투보다 긴 편지지가 봉투 아래로 삐져나오지 않게 자른다.
              clipper: _BottomClipper(envelope.bottom - 4),
              child: Transform(
                transform:
                    Matrix4.translationValues(
                        layout.size.width / 2,
                        pose.crease,
                        0,
                      )
                      ..scaleByDouble(pose.letterScale, pose.letterScale, 1, 1)
                      ..translateByDouble(
                        -layout.size.width / 2,
                        -letterCrease,
                        0,
                        1,
                      ),
                child: letter,
              ),
            ),
          ),
          placed(
            // 편지지가 봉투 뒤로 이어지므로 봉투 위에서도 편지를 끌어 올릴 수 있다.
            IgnorePointer(
              child: PostcardEnvelopeFront(
                flap: pose.flap,
                seams: pose.seams,
                wax: pose.wax,
                stain: pose.stain,
              ),
            ),
          ),
          if (sealColor case final color? when pose.crumbs > 0)
            placed(
              IgnorePointer(
                child: CustomPaint(painter: _CrumbPainter(pose.crumbs, color)),
              ),
            ),
          if (onSealTap case final onTap?)
            Positioned.fromRect(
              rect: envelope,
              child: Semantics(
                button: true,
                label: sealLabel,
                onTap: onTap,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTap: onTap,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BottomClipper extends CustomClipper<Rect> {
  const _BottomClipper(this.bottom);

  final double bottom;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-size.width, -size.height, size.width * 2, bottom);

  @override
  bool shouldReclip(_BottomClipper oldClipper) => bottom != oldClipper.bottom;
}

/// 봉인이 떨어질 때 함께 떨어지는 왁스 부스러기 세 조각.
class _CrumbPainter extends CustomPainter {
  const _CrumbPainter(this.elapsed, this.color);

  final double elapsed;
  final Color color;

  // 시작 자리, 떨어지는 거리, 크기, 도는 각도.
  static const _crumbs = [
    (Offset(128, 176), Offset(-10, 58), 3.5, 90.0),
    (Offset(168, 190), Offset(5, 46), 2.5, -140.0),
    (Offset(214, 172), Offset(14, 62), 3.0, 170.0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final (index, (from, fall, width, turn)) in _crumbs.indexed) {
      final k = _span(elapsed, .02 + index * .03, .44 + index * .03);
      if (k <= 0 || k >= 1) continue;
      canvas
        ..save()
        ..translate(from.dx + fall.dx * k, from.dy + fall.dy * k * k)
        ..rotate(turn * k * math.pi / 180)
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(0, 0, width, width * .8),
            Radius.circular(width * .35),
          ),
          Paint()
            ..color = color.withValues(
              alpha: .8 * (1 - math.max(0, k - .6) / .4),
            ),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_CrumbPainter oldDelegate) =>
      elapsed != oldDelegate.elapsed || color != oldDelegate.color;
}

/// 사진 쪽과 글 쪽이 이어진 편지지. [fold]만큼 펼친다.
class FoldingLetter extends StatelessWidget {
  const FoldingLetter({
    super.key,
    required this.fold,
    required this.photoHeight,
    required this.photos,
    required this.body,
  });

  /// 0이면 사진 쪽이 글 위로 접혔고 180이면 다 펼쳤다.
  final double fold;
  final double photoHeight;
  final Widget photos;
  final Widget body;

  static const _shadows = [
    BoxShadow(color: Color(0x4D000000), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x4D000000), blurRadius: 38, offset: Offset(0, 18)),
  ];
  static const _creaseShade = Color(0xFF463A28);
  static const _dim = Color(0xFF2A2118);

  @override
  Widget build(BuildContext context) {
    final folded = fold < 90;
    final open = fold >= 180;
    final front = math.min(fold, 90) * math.pi / 180;
    final behind = math.max(fold, 90) * math.pi / 180;
    final cast = 1 - _span(fold, 0, 60);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: EdgeInsets.only(top: photoHeight),
          child: DecoratedBox(
            decoration: PostcardPaper.letter.decoration(boxShadow: _shadows),
            child: Stack(
              children: [
                _shade(top: 0, height: 26, from: _creaseShade, alpha: .15),
                if (cast > 0)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: photoHeight * math.cos(front) - 4,
                    height: 30 + 30 * math.sin(front),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0, .4, 1],
                          colors: [
                            paperShade.withValues(alpha: .26 * cast),
                            paperShade.withValues(alpha: .08 * cast),
                            paperShade.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                // 접히는 동안 덮인 글이 아래로 비치지 않게 감춘다.
                Opacity(
                  opacity: open ? 1 : _span(fold, 15, 90),
                  child: ExcludeSemantics(excluding: !open, child: body),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: photoHeight,
          child: Visibility(
            visible: !folded,
            maintainState: true,
            child: Transform(
              alignment: Alignment.bottomCenter,
              transform: open
                  ? Matrix4.identity()
                  : paperHinge(fold - 180, distance: 3000, eyeY: 77),
              child: DecoratedBox(
                decoration: PostcardPaper.letter.decoration(
                  boxShadow: open ? _shadows.sublist(0, 1) : null,
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    photos,
                    _shade(
                      bottom: 0,
                      height: 16,
                      from: _creaseShade,
                      alpha: .11,
                      upward: true,
                    ),
                    if (!open)
                      ColoredBox(
                        color: _dim.withValues(alpha: .24 * math.sin(behind)),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (folded)
          Positioned(
            left: 0,
            right: 0,
            top: photoHeight,
            height: photoHeight,
            child: Transform(
              alignment: Alignment.topCenter,
              transform: paperHinge(fold, distance: 3000, eyeY: 77),
              child: DecoratedBox(
                decoration: PostcardPaper.letterBack.decoration(
                  alignment: const Alignment(0, .5),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _shade(top: 0, height: 16, from: Colors.white, alpha: .85),
                    const Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 1,
                      child: ColoredBox(color: Color(0x385C4C34)),
                    ),
                    ColoredBox(
                      color: _dim.withValues(alpha: .09 * math.sin(front)),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  static Widget _shade({
    double? top,
    double? bottom,
    required double height,
    required Color from,
    required double alpha,
    bool upward = false,
  }) => Positioned(
    left: 0,
    right: 0,
    top: top,
    bottom: bottom,
    height: height,
    child: IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: upward ? Alignment.bottomCenter : Alignment.topCenter,
            end: upward ? Alignment.topCenter : Alignment.bottomCenter,
            colors: [
              from.withValues(alpha: alpha),
              from.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    ),
  );
}

/// 위아래 끝에서 내용이 흐려지며 사라지게 한다. 흐릴 것이 없으면 겹을 만들지 않는다.
class EdgeFade extends SingleChildRenderObjectWidget {
  const EdgeFade({
    super.key,
    this.start = 0,
    this.top = 0,
    this.bottom = 0,
    required Widget super.child,
  });

  /// 이 높이까지는 보이지 않는다.
  final double start;

  /// [start]부터 다 보일 때까지의 높이.
  final double top;

  /// 아래 끝에서 흐려지는 높이.
  final double bottom;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderEdgeFade(start, top, bottom);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderEdgeFade).update(start, top, bottom);
}

class _RenderEdgeFade extends RenderProxyBox {
  _RenderEdgeFade(this._start, this._top, this._bottom);

  double _start;
  double _top;
  double _bottom;

  void update(double start, double top, double bottom) {
    if (start == _start && top == _top && bottom == _bottom) return;
    _start = start;
    _top = top;
    _bottom = bottom;
    markNeedsPaint();
  }

  @override
  ShaderMaskLayer? get layer => super.layer as ShaderMaskLayer?;

  @override
  void paint(PaintingContext context, Offset offset) {
    if ((_top == 0 && _bottom == 0) || size.isEmpty) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    const solid = Color(0xFFFFFFFF);
    const clear = Color(0x00FFFFFF);
    final height = size.height;
    final fadeEnd = ((_start + _top) / height).clamp(0.0, 1.0);
    final mask = (layer ?? ShaderMaskLayer())
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(0, height),
        [_top > 0 ? clear : solid, solid, solid, _bottom > 0 ? clear : solid],
        [
          (_start / height).clamp(0.0, fadeEnd),
          fadeEnd,
          (1 - _bottom / height).clamp(fadeEnd, 1.0),
          1,
        ],
      )
      ..maskRect = offset & size
      ..blendMode = BlendMode.dstIn;
    layer = mask;
    context.pushLayer(mask, super.paint, offset);
  }

  @override
  bool get alwaysNeedsCompositing => child != null;
}
