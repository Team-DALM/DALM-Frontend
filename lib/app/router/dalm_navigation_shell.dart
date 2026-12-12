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
    duration: const Duration(milliseconds: 180),
    value: 1,
  );

  int? _previousIndex;

  @override
  void didUpdateWidget(covariant DalmTabTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index) return;

    _previousIndex = oldWidget.index;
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
    final active = widget.index;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final progress = reduceMotion ? 1.0 : _controller.value;
        return Stack(
          fit: StackFit.expand,
          children: [
            for (var i = 0; i < widget.children.length; i++)
              if (i != active)
                _branch(i, visible: i == _previousIndex && progress < 1),
            _branch(
              active,
              visible: true,
              opacity: Curves.easeOut.transform(progress),
            ),
          ],
        );
      },
    );
  }

  Widget _branch(int index, {required bool visible, double opacity = 1}) {
    final active = index == widget.index;
    return Offstage(
      key: ValueKey(index),
      offstage: !visible,
      child: TickerMode(
        enabled: active,
        child: ExcludeFocus(
          excluding: !active,
          child: ExcludeSemantics(
            excluding: !active,
            child: IgnorePointer(
              ignoring: !active,
              child: Opacity(opacity: opacity, child: widget.children[index]),
            ),
          ),
        ),
      ),
    );
  }
}
