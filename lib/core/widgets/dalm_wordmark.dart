import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:flutter/material.dart';

/// 화면 위쪽에 두는 `DALM` 글자 로고. 오늘 화면, 온보딩, 로그인이 같이 쓴다.
class DalmWordmark extends StatelessWidget {
  const DalmWordmark({super.key, this.color = DalmColors.textPrimary});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      'DALM',
      style: TextStyle(
        color: color,
        letterSpacing: 2.8,
        fontWeight: FontWeight.w800,
        fontSize: 19,
      ),
    );
  }
}
