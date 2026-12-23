import 'dart:math' as math;

import 'package:flutter/material.dart';

/// 엽서 화면에 쓰는 종이. 720픽셀 무늬를 이어 붙여 어떤 크기든 채운다.
enum PostcardPaper {
  /// 편지지의 글 쓰는 쪽.
  letter('paper', Color(0xFFFBF8F1), 400),

  /// 접었을 때 보이는 편지지 바깥쪽.
  letterBack('paper_back', Color(0xFFF7F3EA), 400),

  /// 봉투 바깥쪽.
  envelope('envelope', Color(0xFFF0E8D8), 360),

  /// 봉투 안감.
  lining('envelope_lining', Color(0xFFDBCEB6), 360);

  const PostcardPaper(this._file, this._color, this._tile);

  final String _file;

  /// 무늬를 읽기 전이나 읽지 못했을 때 보이는 색.
  final Color _color;

  /// 무늬 한 장을 펼치는 폭(pt).
  final double _tile;

  AssetImage get image => AssetImage('assets/postcard/$_file.webp');

  BoxDecoration decoration({
    BorderRadius? borderRadius,
    List<BoxShadow>? boxShadow,
    AlignmentGeometry alignment = Alignment.topLeft,
  }) => BoxDecoration(
    color: _color,
    borderRadius: borderRadius,
    boxShadow: boxShadow,
    image: DecorationImage(
      image: image,
      repeat: ImageRepeat.repeat,
      alignment: alignment,
      scale: 720 / _tile,
    ),
  );
}

/// 종이 그늘에 쓰는 갈색.
const paperShade = Color(0xFF3C2E1C);

/// 종이 위 작은 글씨와 아이콘의 색.
const paperCaption = Color(0xFF6F6B65);

/// 위쪽 [hinge]를 축으로 [degrees]만큼 앞뒤로 도는 종이.
///
/// [distance]는 눈과 종이 사이의 거리. 멀수록 원근이 약하다.
/// [eyeY]는 축에서 눈높이까지의 거리다.
Matrix4 paperHinge(double degrees, {double distance = 1100, double eyeY = 0}) =>
    Matrix4.translationValues(0, eyeY, 0)
      ..multiply(Matrix4.identity()..setEntry(3, 2, -1 / distance))
      ..multiply(Matrix4.translationValues(0, -eyeY, 0))
      ..rotateX(degrees * math.pi / 180);
