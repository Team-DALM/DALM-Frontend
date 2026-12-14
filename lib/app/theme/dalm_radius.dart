import 'package:flutter/material.dart';

/// 버튼·배지의 모서리. 알약처럼 완전히 둥글게 하지 않고 모서리만 살짝 둥글린다.
/// 떠 있는 하단 바만 알약 모양으로 따로 둔다.
abstract final class DalmRadius {
  /// 높이 40~56의 버튼. Apple 로그인 버튼의 모서리와 같은 값이다.
  static const button = BorderRadius.all(Radius.circular(12));

  /// 사진 위 날짜 같은 작은 배지와 높이 36 안팎의 작은 버튼.
  static const small = BorderRadius.all(Radius.circular(8));

  static const buttonShape = RoundedRectangleBorder(borderRadius: button);
  static const smallShape = RoundedRectangleBorder(borderRadius: small);
}
