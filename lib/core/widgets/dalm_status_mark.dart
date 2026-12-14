import 'package:flutter/material.dart';

import '../../app/theme/dalm_colors.dart';

enum DalmStatusTone { calm, caution, error }

/// 상태 화면 맨 위에 두는 표시. 앱 색을 옅게 깐 둥근 사각형 위에 선 아이콘 하나.
class DalmStatusMark extends StatelessWidget {
  const DalmStatusMark({
    super.key,
    required this.icon,
    this.tone = DalmStatusTone.calm,
  });

  final IconData icon;
  final DalmStatusTone tone;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (tone) {
      DalmStatusTone.calm => (
        DalmColors.statusCalmBackground,
        DalmColors.statusCalmForeground,
      ),
      DalmStatusTone.caution => (
        DalmColors.statusCautionBackground,
        DalmColors.statusCautionForeground,
      ),
      DalmStatusTone.error => (
        DalmColors.statusErrorBackground,
        DalmColors.statusErrorForeground,
      ),
    };
    return ExcludeSemantics(
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Icon(icon, size: 34, color: foreground),
      ),
    );
  }
}
