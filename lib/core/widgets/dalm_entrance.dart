import 'package:flutter/material.dart';

/// 화면 내용이 처음 나타날 때 살짝 떠오르며 서서히 보이게 한다.
///
/// 로딩이 끝나 내용이 뜨는 자리에 감싸서, 내용이 갑자기 튀어나오지 않게 한다.
/// 기기에서 동작 줄이기를 켰으면 움직임 없이 바로 보여 준다.
class DalmEntrance extends StatefulWidget {
  const DalmEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
  });

  final Widget child;

  /// 나타나기 전에 기다리는 시간. 여러 덩어리를 차례로 보여 줄 때 쓴다.
  final Duration delay;

  static const duration = Duration(milliseconds: 360);
  static const _rise = 12.0;

  @override
  State<DalmEntrance> createState() => _DalmEntranceState();
}

class _DalmEntranceState extends State<DalmEntrance>
    with SingleTickerProviderStateMixin {
  // 진입 효과가 끝나 래퍼를 제거할 때도 하위 애니메이션 상태를 유지한다.
  final _contentKey = GlobalKey();

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.delay + DalmEntrance.duration,
  );
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      widget.delay.inMicroseconds / _controller.duration!.inMicroseconds,
      1,
      curve: Curves.easeOutCubic,
    ),
  );

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return AnimatedBuilder(
      animation: _progress,
      child: KeyedSubtree(key: _contentKey, child: widget.child),
      builder: (context, child) {
        // 다 나타난 뒤에는 겹(레이어)을 남기지 않는다.
        if (_progress.isCompleted) return child!;
        return Opacity(
          opacity: _progress.value,
          child: Transform.translate(
            offset: Offset(0, DalmEntrance._rise * (1 - _progress.value)),
            child: child,
          ),
        );
      },
    );
  }
}
