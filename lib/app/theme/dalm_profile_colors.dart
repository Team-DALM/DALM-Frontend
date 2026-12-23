import 'package:flutter/material.dart';

/// 시선 화면의 그래프 색. 가장 많은 것만 먹색(`DalmColors.textPrimary`)으로
/// 그리고, 나머지는 여기 있는 따뜻한 회색으로 둔다.
abstract final class DalmProfileColors {
  /// 가장 많은 것이 아닌 막대와 점.
  static const chartRest = Color(0xFF8B867C);

  /// 사진이 없는 칸의 작은 점.
  static const chartEmpty = Color(0xFFCFC8BA);
}
