import 'package:flutter/material.dart';

/// 제목과 감성 문구, 일반 UI, 엽서 본문에 쓰는 서체입니다.
abstract final class DalmTypography {
  static const pretendard = 'Pretendard';
  static const maruBuri = 'MaruBuri';
  static const gowunBatang = 'GowunBatang';

  static const serifDisplay = TextStyle(
    fontFamily: maruBuri,
    fontSize: 26,
    height: 1.44,
    fontWeight: FontWeight.w400,
  );
  static const serifHeadline = TextStyle(
    fontFamily: maruBuri,
    fontSize: 20,
    height: 1.44,
    fontWeight: FontWeight.w400,
  );
  static const serifBody = TextStyle(
    fontFamily: maruBuri,
    fontSize: 16,
    height: 1.44,
    fontWeight: FontWeight.w400,
  );
  static const postcardBody = TextStyle(
    fontFamily: gowunBatang,
    fontFamilyFallback: [pretendard],
    fontSize: 16,
    height: 1.44,
    fontWeight: FontWeight.w400,
  );
  static const title = TextStyle(
    fontFamily: pretendard,
    fontSize: 16,
    height: 1.2,
    fontWeight: FontWeight.w700,
  );
  static const button = TextStyle(
    fontFamily: pretendard,
    fontSize: 15,
    height: 1.2,
    fontWeight: FontWeight.w600,
  );
  static const body = TextStyle(
    fontFamily: pretendard,
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w400,
  );
  static const bodyBold = TextStyle(
    fontFamily: pretendard,
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w700,
  );
  static const caption = TextStyle(
    fontFamily: pretendard,
    fontSize: 12,
    height: 1.4,
    fontWeight: FontWeight.w400,
  );
}
