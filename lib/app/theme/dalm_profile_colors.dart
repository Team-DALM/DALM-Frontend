import 'package:flutter/material.dart';

/// 프로필 인사이트 카드에서 사용하는 전용 색상 토큰입니다.
abstract final class DalmProfileColors {
  static const cardMuted = Color(0xFFB9BDCA);
  static const cardAccent = Color(0xFFD4BD8A);
  static const analysisTrack = Color(0xFFD8D5CF);
  static const analysisBlue = Color(0xFF6D7FA6);

  // 월별 시선 그래프의 파스텔 색. 브랜드의 청회색·금색·세이지를 밝게 푼 것으로,
  // 그래프마다 한 가지 색만 쓰고 가장 중요한 값만 진한 쪽을 쓴다.
  static const pastelBlue = Color(0xFFABB8D6);
  static const pastelGold = Color(0xFFE8D5AC);
  static const pastelSage = Color(0xFFB3C8B9);
  static const pastelSageLight = Color(0xFFDCE6DF);
  static const pastelCoral = Color(0xFFF2C3B5);
  static const pastelLavender = Color(0xFFC9C1DD);
}
