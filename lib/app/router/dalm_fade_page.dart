import 'package:flutter/material.dart';

/// 옆에서 밀려 들어오지 않고 제자리에서 서서히 나타나는 화면.
///
/// 시작 화면 다음에 오는 화면처럼, 앞 화면에서 "이어지는" 느낌이 아니라
/// "바뀌는" 느낌이 맞는 곳에 쓴다. 이 화면 위에 다른 화면이 올라올 때의
/// 움직임은 플랫폼 기본을 그대로 따른다.
class DalmFadePage<T> extends Page<T> {
  const DalmFadePage({
    required this.child,
    this.duration = const Duration(milliseconds: 420),
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  });

  final Widget child;
  final Duration duration;

  @override
  Route<T> createRoute(BuildContext context) => _DalmFadePageRoute<T>(this);
}

class _DalmFadePageRoute<T> extends PageRoute<T>
    with MaterialRouteTransitionMixin<T> {
  _DalmFadePageRoute(DalmFadePage<T> page) : super(settings: page);

  DalmFadePage<T> get _page => settings as DalmFadePage<T>;

  @override
  Widget buildContent(BuildContext context) => _page.child;

  @override
  bool get maintainState => true;

  // 아래 화면이 옆으로 밀리지 않고 제자리에 있도록 한다.
  @override
  bool get fullscreenDialog => true;

  @override
  Duration get transitionDuration => _page.duration;

  @override
  Duration get reverseTransitionDuration => _page.duration;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      // 들어오는 움직임은 빼고, 위에 다른 화면이 올 때의 움직임만 기본을 쓴다.
      child: super.buildTransitions(
        context,
        kAlwaysCompleteAnimation,
        secondaryAnimation,
        child,
      ),
    );
  }
}
