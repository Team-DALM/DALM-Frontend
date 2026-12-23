import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'authenticated_network_image_provider.dart';

/// 당겨서 새로고침.
///
/// 머티리얼의 흰 동그라미 대신, 목록이 내려오며 생긴 자리에 가는 선의 두 고리가
/// 그려진다. 다 당기면 두 고리가 서로 걸리고(시작 화면의 로고처럼), 새로고침하는
/// 동안에는 목록을 그만큼 내려 둔 채 고리가 천천히 돈다.
class DalmRefresh extends StatefulWidget {
  const DalmRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.edgeOffset = 0,
    this.color = DalmColors.textPrimary,
  });

  final RefreshCallback onRefresh;
  final Widget child;

  /// 고리를 그릴 자리의 위쪽 여백. 상태 바 아래까지 그려지는 화면에서 쓴다.
  final double edgeOffset;
  final Color color;

  @override
  State<DalmRefresh> createState() => _DalmRefreshState();
}

class _DalmRefreshState extends State<DalmRefresh>
    with TickerProviderStateMixin {
  /// 새로고침하는 동안 목록을 내려 두는 높이.
  static const _holdExtent = 56.0;

  /// 당긴 거리(px). 손을 떼면 새로고침되는 거리로 나눈 값은 [_progress].
  final _pulled = ValueNotifier<double>(0);
  double _threshold = 120;
  double _clampedDrag = 0;

  late final AnimationController _hold = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    reverseDuration: const Duration(milliseconds: 260),
  );

  /// 새로고침이 일찍 끝나도 이만큼은 보여 준다.
  late final AnimationController _minimum = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  RefreshIndicatorStatus? _status;

  bool get _refreshing =>
      _status == RefreshIndicatorStatus.snap ||
      _status == RefreshIndicatorStatus.refresh;

  @override
  void dispose() {
    _pulled.dispose();
    _hold.dispose();
    _spin.dispose();
    _minimum.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    // RefreshIndicator가 새로고침을 거는 거리와 같다(화면 높이의 1/6).
    _threshold = n.metrics.viewportDimension * 0.25 / 1.5;
    // iOS는 목록이 튕겨 내려오고(pixels < 0), Android는 끝에서 더 당긴 만큼
    // 넘침 알림이 온다.
    if (n is OverscrollNotification && n.dragDetails != null) {
      _clampedDrag = math.max(0, _clampedDrag - n.overscroll);
    } else if (n is ScrollEndNotification ||
        (n is ScrollUpdateNotification && n.dragDetails == null)) {
      _clampedDrag = 0;
    }
    final bounced = math.max(0.0, n.metrics.minScrollExtent - n.metrics.pixels);
    _pulled.value = bounced + _clampedDrag;
    return false;
  }

  /// 금방 끝나는 새로고침도 고리가 한 번은 돌고 들어가게 잠깐 머문다.
  Future<void> _run() async {
    AuthenticatedNetworkImageProvider.retryFailed();
    await widget.onRefresh();
    try {
      await _minimum.forward().orCancel;
    } on TickerCanceled {
      // 새로고침 중에 화면이 닫혔다.
    }
  }

  void _onStatus(RefreshIndicatorStatus? status) {
    final was = _status;
    _status = status;
    switch (status) {
      case RefreshIndicatorStatus.armed:
        if (was == RefreshIndicatorStatus.drag) HapticFeedback.lightImpact();
      case RefreshIndicatorStatus.snap:
        _hold.forward();
        _spin.repeat();
        _minimum.forward(from: 0);
      case RefreshIndicatorStatus.done:
      case RefreshIndicatorStatus.canceled:
        _hold.reverse().whenComplete(() {
          // 다음에 당길 때는 고리가 바로 선 채로 그려지게 되돌린다.
          if (!_refreshing) _spin.reset();
        });
      case RefreshIndicatorStatus.drag:
      case RefreshIndicatorStatus.refresh:
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final hold = CurvedAnimation(
      parent: _hold,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return ClipRect(
      child: Stack(
        children: [
          AnimatedBuilder(
            animation: hold,
            builder: (context, child) => Transform.translate(
              // 위 여백(상태 바)까지 함께 내려야 그 아래에 고리 자리가 생긴다.
              offset: Offset(0, hold.value * (_holdExtent + widget.edgeOffset)),
              child: child,
            ),
            child: NotificationListener<ScrollNotification>(
              onNotification: _onScroll,
              child: RefreshIndicator.noSpinner(
                onRefresh: _run,
                onStatusChange: _onStatus,
                child: widget.child,
              ),
            ),
          ),
          Positioned(
            top: widget.edgeOffset,
            left: 0,
            right: 0,
            height: _holdExtent * 2,
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: Listenable.merge([_pulled, hold, _spin]),
                builder: (context, _) {
                  // 목록이 내려와 생긴 틈의 가운데에 둔다.
                  final gap =
                      _pulled.value +
                      hold.value * (_holdExtent + widget.edgeOffset) -
                      widget.edgeOffset;
                  // 손을 떼면 새로고침되는 순간부터는 두 고리를 다 그린다.
                  final progress =
                      _refreshing ||
                          _hold.isAnimating ||
                          _status == RefreshIndicatorStatus.armed
                      ? 1.0
                      : (_pulled.value / _threshold).clamp(0.0, 1.0);
                  final shown = _refreshing
                      ? 1.0
                      : _hold.isAnimating
                      ? hold.value
                      : (progress * 1.6).clamp(0.0, 1.0);
                  // 목록이 위 여백 아래로 내려와 틈이 생기기 전에는 사진·글 위에
                  // 겹치지 않게 숨긴다.
                  final opacity = math.min(shown, (gap / 18).clamp(0.0, 1.0));
                  return Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: math.max(0, math.min(gap, _holdExtent) / 2 - 9),
                      ),
                      child: Opacity(
                        opacity: opacity,
                        child: CustomPaint(
                          size: const Size(32, 18),
                          painter: _RingsPainter(
                            progress: progress,
                            turn: _spin.value,
                            color: widget.color,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 가는 선의 두 고리. [progress]만큼 선이 그려지고, 1이면 서로 걸린다.
/// [turn]은 새로고침하는 동안 두 고리가 함께 도는 정도(0~1이 한 바퀴)다.
class _RingsPainter extends CustomPainter {
  const _RingsPainter({
    required this.progress,
    required this.turn,
    required this.color,
  });

  final double progress;
  final double turn;
  final Color color;

  static const _radius = 6.5;
  static const _stroke = 1.6;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round;
    final eased = Curves.easeOut.transform(progress);
    // 떨어져 있던 두 고리가 다 당기면 서로 겹쳐 걸린다.
    final half = lerpDouble(9, 4.5, Curves.easeInOut.transform(progress))!;
    final sweep = math.pi * 2 * eased;

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(turn * math.pi * 2);
    final left = Rect.fromCircle(center: Offset(-half, 0), radius: _radius);
    final right = Rect.fromCircle(center: Offset(half, 0), radius: _radius);
    // 왼쪽은 시계 방향, 오른쪽은 반대 방향으로 위에서부터 그린다.
    canvas.drawArc(left, -math.pi / 2, sweep, false, paint);
    canvas.drawArc(right, -math.pi / 2, -sweep, false, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RingsPainter old) =>
      old.progress != progress || old.turn != turn || old.color != color;
}
