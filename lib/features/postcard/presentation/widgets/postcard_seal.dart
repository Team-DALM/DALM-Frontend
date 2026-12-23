import 'package:flutter/material.dart';

/// 엽서 봉투를 여미는 왁스 봉인 한 가지.
///
/// 지금은 모든 엽서에 [basic]만 쓴다. 봉인을 늘릴 때는 그림 두 장과 색을 더하고,
/// 어느 엽서에 어떤 봉인을 찍을지만 정하면 된다.
@immutable
final class PostcardSeal {
  const PostcardSeal._(this._name, this.color);

  /// 두 원이 겹친 DALM 봉인.
  static const basic = PostcardSeal._('dalm', Color(0xFF761C21));

  final String _name;

  /// 봉인을 뗄 때 떨어지는 부스러기의 색.
  final Color color;

  /// 문양이 찍힌 왁스.
  AssetImage get stamped => AssetImage('assets/postcard/seal_$_name.webp');

  /// 문양을 찍기 전의 왁스. 봉인을 뗀 뒤 뒷면에도 쓴다.
  AssetImage get blank =>
      AssetImage('assets/postcard/seal_${_name}_blank.webp');
}
