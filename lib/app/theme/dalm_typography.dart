import 'package:flutter/material.dart';

/// 제목과 감성 문구, 일반 UI, 엽서 본문에 쓰는 서체입니다.
///
/// 글자 간격을 비워 두면 Material이 정한 넓은 간격(0.25~0.5)이 더해져 한글이
/// 성글어 보인다. 그래서 서체마다 간격을 적어 둔다.
abstract final class DalmTypography {
  static const pretendard = 'Pretendard';
  static const maruBuri = 'MaruBuri';
  static const gowunBatang = 'GowunBatang';

  static const serifDisplay = TextStyle(
    fontFamily: maruBuri,
    fontSize: 26,
    height: 1.44,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );
  static const serifHeadline = TextStyle(
    fontFamily: maruBuri,
    fontSize: 20,
    height: 1.44,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );
  static const serifBody = TextStyle(
    fontFamily: maruBuri,
    fontSize: 16,
    height: 1.44,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );
  static const postcardBody = TextStyle(
    fontFamily: gowunBatang,
    fontFamilyFallback: [pretendard],
    fontSize: 16,
    height: 1.44,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.25,
  );

  /// 화면을 대표하는 큰 문장(오늘 탭의 질문, 시선의 한 줄 요약).
  static const display = TextStyle(
    fontFamily: pretendard,
    fontSize: 28,
    height: 37 / 28,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.6,
  );
  static const title = TextStyle(
    fontFamily: pretendard,
    fontSize: 16,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
  );
  static const button = TextStyle(
    fontFamily: pretendard,
    fontSize: 15,
    height: 1.2,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );
  static const body = TextStyle(
    fontFamily: pretendard,
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );
  static const bodyBold = TextStyle(
    fontFamily: pretendard,
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );
  static const caption = TextStyle(
    fontFamily: pretendard,
    fontSize: 12,
    height: 1.4,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );
}
