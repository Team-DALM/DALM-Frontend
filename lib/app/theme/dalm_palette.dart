import 'package:flutter/material.dart';

/// Figma에서 추출한 원시 색상입니다. 화면에서는 [DalmColors]를 우선 사용합니다.
abstract final class DalmPalette {
  static const black = Color(0xFF000000);
  static const white = Color(0xFFFFFFFF);
  static const deepInk = Color(0xFF11141B);
  static const ink = Color(0xFF292D35);
  static const stone = Color(0xFF6F6D68);
  static const secondary = Color(0xFF878686);
  static const warmSecondary = Color(0xFF77736D);
  static const disabled = Color(0xFFA2A19E);
  static const cream = Color(0xFFFCFAF6);
  static const parchment = Color(0xFFF4F0E8);
  static const border = Color(0xFFE6E1D8);
  static const warmBorder = Color(0xFFD8D2C8);
  static const slateBlue = Color(0xFF64749A);
  static const brandBlue = Color(0xFF8492B2);
  static const gold = Color(0xFFC8A96B);
  static const amber = Color(0xFFEEB239);
  static const coral = Color(0xFFE98B72);
  static const sage = Color(0xFF728B7A);
  static const coralSoft = Color(0xFFFFF1EB);
  static const slateBlueSoft = Color(0xFFF2F4F8);
  static const goldSoft = Color(0xFFF8F4E8);
  static const sageSoft = Color(0xFFEDF3EE);
  static const amberSoft = Color(0xFFFFF6DD);
  static const brandBlueSoft = Color(0xFFEEF0F7);
  static const stoneSoft = Color(0xFFF2F0EC);
  static const warmSoft = Color(0xFFF7F1EC);
  static const inkSoft = Color(0xFFEDEEF0);
  // 상태 표시 타일. 바탕색 위에서도 보이도록 *Soft보다 한 단계 진하다.
  static const slateBlueTint = Color(0xFFE2E7F0);
  static const goldTint = Color(0xFFF2E6C9);
  static const goldDeep = Color(0xFFA5823A);
  static const coralTint = Color(0xFFF6DED4);
  static const coralDeep = Color(0xFFC96A50);
  // 먹색 바탕 위에서 보이도록 밝힌 색.
  static const sageLight = Color(0xFF8FB39A);
  static const slateBlueLight = Color(0xFF97A6CC);
  static const kakaoYellow = Color(0xFFFEE500);
  static const kakaoText = Color(0xD9000000);
}
