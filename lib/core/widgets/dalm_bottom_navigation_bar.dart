import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/theme/dalm_colors.dart';
import '../../app/theme/dalm_typography.dart';

class DalmBottomNavigationBar extends StatelessWidget {
  const DalmBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  }) : assert(
         currentIndex >= 0 && currentIndex < _items.length,
         'currentIndex가 바텀 네비게이션 범위를 벗어났습니다.',
       );

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const List<_DalmBottomNavigationItem> _items = [
    _DalmBottomNavigationItem(
      label: '오늘',
      assetPath: 'assets/icons/nav_home.svg',
    ),
    _DalmBottomNavigationItem(
      label: '순간들',
      assetPath: 'assets/icons/nav_moments.svg',
    ),
    _DalmBottomNavigationItem(
      label: '엽서함',
      assetPath: 'assets/icons/nav_postcards.svg',
    ),
    _DalmBottomNavigationItem(
      label: '나',
      assetPath: 'assets/icons/nav_profile.svg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(48));
    final labelHeight = MediaQuery.textScalerOf(context).scale(12);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: Color(0x180E1521),
              blurRadius: 14,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: Container(
              height: 50 + labelHeight,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: DalmColors.navigationBackground.withValues(alpha: .82),
                borderRadius: radius,
                border: Border.all(color: Colors.white.withValues(alpha: .8)),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AnimatedAlign(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    alignment: AlignmentDirectional(
                      -1 + 2 * currentIndex / (_items.length - 1),
                      0,
                    ),
                    child: FractionallySizedBox(
                      widthFactor: 1 / _items.length,
                      heightFactor: 1,
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          color: DalmColors.textPrimary,
                          borderRadius: radius,
                        ),
                      ),
                    ),
                  ),
                  Material(
                    type: MaterialType.transparency,
                    child: Row(
                      children: List.generate(_items.length, _buildItem),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildItem(int index) {
    final item = _items[index];
    final isSelected = currentIndex == index;

    final color = isSelected ? Colors.white : DalmColors.navigationInactive;

    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: item.label,
        child: InkWell(
          onTap: () => onTap(index),
          child: ExcludeSemantics(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox.square(
                  dimension: 22,
                  child: Center(
                    child: SvgPicture.asset(
                      item.assetPath,
                      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.label,
                  style: DalmTypography.caption.copyWith(
                    color: color,
                    height: 1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DalmBottomNavigationItem {
  const _DalmBottomNavigationItem({
    required this.label,
    required this.assetPath,
  });

  final String label;
  final String assetPath;
}
