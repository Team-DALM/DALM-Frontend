import 'package:flutter/material.dart';

import 'dalm_colors.dart';

/// 줄과 줄을 나누는 가는 선.
///
/// 두께 0은 화면이 그릴 수 있는 가장 가는 선(실제 픽셀 하나)이다.
/// [Divider]는 `DalmTheme`에서 같은 선을 쓰므로 색과 두께를 따로 적지 않는다.
abstract final class DalmLine {
  static const side = BorderSide(color: DalmColors.warmBorder, width: 0);
  static const bottom = Border(bottom: side);
}
