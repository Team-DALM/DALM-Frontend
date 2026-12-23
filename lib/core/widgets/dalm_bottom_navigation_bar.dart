import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/theme/dalm_colors.dart';
import '../../l10n/l10n.dart';

class DalmBottomNavigationBar extends StatelessWidget {
  const DalmBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  }) : assert(
         currentIndex >= 0 && currentIndex < _itemCount,
         'currentIndex가 바텀 네비게이션 범위를 벗어났습니다.',
       );

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _itemCount = 4;

  /// 탭 이름은 화면 언어를 따르므로 그릴 때마다 만든다.
  static List<_DalmBottomNavigationItem> _itemsOf(AppLocalizations l10n) => [
    _DalmBottomNavigationItem(
      label: l10n.commonToday,
      assetPath: 'assets/icons/nav_home.svg',
    ),
    _DalmBottomNavigationItem(
      label: l10n.coreNavMoments,
      assetPath: 'assets/icons/nav_moments.svg',
    ),
    _DalmBottomNavigationItem(
      label: l10n.coreNavPostcards,
      assetPath: 'assets/icons/nav_postcards.svg',
    ),
    _DalmBottomNavigationItem(
      label: l10n.coreNavMe,
      assetPath: 'assets/icons/nav_profile.svg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // 하단 바는 다른 버튼과 달리 알약 모양으로 둔다.
    const radius = BorderRadius.all(Radius.circular(48));
    final items = _itemsOf(context.l10n);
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
              height: 56,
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
                      -1 + 2 * currentIndex / (items.length - 1),
                      0,
                    ),
                    child: FractionallySizedBox(
                      widthFactor: 1 / items.length,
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
                      children: [
                        for (final (index, item) in items.indexed)
                          _buildItem(index, item),
                      ],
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

  Widget _buildItem(int index, _DalmBottomNavigationItem item) {
    final isSelected = currentIndex == index;

    final color = isSelected ? Colors.white : DalmColors.navigationInactive;

    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: item.label,
        // 이름은 각 탭 화면의 제목이 알려 준다. 여기서는 화면 낭독용으로만 남긴다.
        child: InkWell(
          onTap: () => onTap(index),
          // 고른 탭이 바로 진해지므로 누를 때 따로 칠하지 않는다.
          highlightColor: Colors.transparent,
          child: ExcludeSemantics(
            child: Center(
              child: SizedBox.square(
                dimension: 24,
                child: SvgPicture.asset(
                  item.assetPath,
                  colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                ),
              ),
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
