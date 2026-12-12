import 'package:dalm/core/widgets/dalm_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class DalmNavigationShell extends StatelessWidget {
  const DalmNavigationShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: DalmBottomNavigationBar(
        currentIndex: navigationShell.currentIndex,
        onTap: _onDestinationSelected,
      ),
    );
  }
}

/// Keeps branch navigators mounted while revealing the selected tab.
class DalmTabTransition extends StatefulWidget {
  const DalmTabTransition({
    super.key,
    required this.index,
    required this.children,
  });

  final int index;
  final List<Widget> children;

  @override
  State<DalmTabTransition> createState() => _DalmTabTransitionState();
}

class _DalmTabTransitionState extends State<DalmTabTransition>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  );

  late List<double> _from = _restingPositions(widget.index);
  late List<double> _to = _restingPositions(widget.index);

  List<double> _restingPositions(int active) => [
    for (var i = 0; i < widget.children.length; i++)
      (i - active).sign.toDouble(),
  ];

  double _position(int index) {
    if (_controller.isCompleted) return _to[index];
    final t = Curves.easeInOutCubicEmphasized.transform(_controller.value);
    return _from[index] + (_to[index] - _from[index]) * t;
  }

  @override
  void didUpdateWidget(covariant DalmTabTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index) return;

    final positions = List.generate(widget.children.length, _position);
    _to = _restingPositions(widget.index);
    // Skip tabs between the two destinations. Only visible pages move.
    _from = [
      for (var i = 0; i < positions.length; i++)
        if (i == widget.index || positions[i].abs() < 1)
          positions[i]
        else
          _to[i],
    ];
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              for (var i = 0; i < widget.children.length; i++)
                _branch(i, reduceMotion ? _to[i] : _position(i)),
            ],
          ),
        );
      },
    );
  }

  Widget _branch(int index, double position) {
    final active = index == widget.index;
    return Offstage(
      key: ValueKey(index),
      offstage: !active && position.abs() >= 1,
      child: TickerMode(
        enabled: active,
        child: ExcludeFocus(
          excluding: !active,
          child: ExcludeSemantics(
            excluding: !active,
            child: IgnorePointer(
              ignoring: !active,
              child: FractionalTranslation(
                translation: Offset(
                  Directionality.of(context) == TextDirection.rtl
                      ? -position
                      : position,
                  0,
                ),
                child: widget.children[index],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
