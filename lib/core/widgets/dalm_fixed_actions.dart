import 'package:flutter/material.dart';

/// Keeps screen actions visible while the body scrolls inside the safe area.
class DalmFixedActions extends StatelessWidget {
  const DalmFixedActions({
    super.key,
    required this.body,
    required this.actions,
    this.padding = const EdgeInsets.fromLTRB(20, 10, 20, 12),
  });

  final Widget body;
  final List<Widget> actions;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(child: body),
        if (actions.isNotEmpty)
          Padding(
            padding: padding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: actions,
            ),
          ),
      ],
    );
  }
}
