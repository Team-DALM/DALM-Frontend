import 'package:flutter/material.dart';

import 'dalm_palette.dart';

/// UI의 역할을 기준으로 사용하는 DALM 색상 토큰입니다.
abstract final class DalmColors {
  static const background = DalmPalette.parchment;
  static const navigationBackground = DalmPalette.cream;
  static const surface = DalmPalette.white;
  static const surfaceMuted = DalmPalette.cream;
  static const profileRecordSurface = DalmPalette.goldSoft;
  static const profileRecordBorder = DalmPalette.warmBorder;
  static const textPrimary = DalmPalette.deepInk;
  static const textSecondary = DalmPalette.secondary;
  static const textWarm = DalmPalette.warmSecondary;
  static const textInk = DalmPalette.ink;
  static const textDisabled = DalmPalette.disabled;
  static const textInverse = DalmPalette.white;
  static const border = DalmPalette.border;
  static const warmBorder = DalmPalette.warmBorder;
  static const navigationInactive = DalmPalette.stone;

  /// 흰 글씨를 얹는 사진을 받는 동안의 바탕.
  static const photoPlaceholder = DalmPalette.stone;

  static const primaryAction = DalmPalette.deepInk;
  static const accentAction = DalmPalette.amber;
  static const secondaryAction = DalmPalette.slateBlue;
  static const emotionalAccent = DalmPalette.gold;
  static const searching = DalmPalette.amber;
  static const matched = DalmPalette.brandBlue;
  static const destructive = DalmPalette.coral;
  static const success = DalmPalette.sage;
  static const kakao = DalmPalette.kakaoYellow;
  static const kakaoText = DalmPalette.kakaoText;

  static const overlay = Color(0x66000000);

  // 상태 화면 맨 위 표시(DalmStatusMark).
  static const statusCalmBackground = DalmPalette.slateBlueTint;
  static const statusCalmForeground = DalmPalette.slateBlue;
  static const statusCautionBackground = DalmPalette.goldTint;
  static const statusCautionForeground = DalmPalette.goldDeep;
  static const statusErrorBackground = DalmPalette.coralTint;
  static const statusErrorForeground = DalmPalette.coralDeep;

  // 먹색 바탕 화면(닮은 순간 상세).
  static const darkBackground = DalmPalette.deepInk;
  static const onDarkScene = DalmPalette.sageLight;
  static const onDarkObject = DalmPalette.slateBlueLight;

  // 사진 검증 실패 사유 칩 배경
  static const rejectionBlurBackground = DalmPalette.goldSoft;
  static const rejectionDarkBackground = DalmPalette.coralSoft;
  static const rejectionScreenshotBackground = DalmPalette.slateBlueSoft;
  static const rejectionTextBackground = DalmPalette.brandBlueSoft;
  static const rejectionQrBackground = DalmPalette.amberSoft;
  static const rejectionSensitiveBackground = DalmPalette.sageSoft;
  static const rejectionUnsafeBackground = DalmPalette.inkSoft;
  static const rejectionAdBackground = DalmPalette.warmSoft;
  static const rejectionDuplicateBackground = DalmPalette.stoneSoft;

  // 사진 편집 화면
  static const photoEditorBackground = DalmPalette.deepInk;
  static const photoEditorSurface = DalmPalette.ink;
  static const photoEditorTextSecondary = DalmPalette.disabled;
  static const photoEditorDivider = DalmPalette.ink;
}
