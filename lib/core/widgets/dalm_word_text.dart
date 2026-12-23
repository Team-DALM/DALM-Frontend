import 'package:flutter/widgets.dart';

import '../formatters/keep_words.dart';

/// 낱말 중간에서 줄이 끊기지 않는 [Text]. 두 줄 이상 될 수 있는 제목과 설명에 쓴다.
///
/// 붙임 문자는 그릴 때만 넣는다. 화면 읽기와 테스트(`find.text`)에는 [Text]처럼
/// 원래 글이 그대로 보인다.
class DalmWordText extends Text {
  const DalmWordText(
    super.data, {
    super.key,
    super.style,
    super.textAlign,
    super.maxLines,
    super.overflow,
  });

  /// 이 위젯이 그리는 것과 똑같은 글. 높이를 미리 잴 때 쓴다.
  static TextSpan span(String text, TextStyle? style) {
    final joined = keepWords(text);
    final spacing = style?.letterSpacing ?? 0;
    return TextSpan(
      text: joined,
      // 글자 간격은 붙임 문자에도 하나씩 더해지므로 절반만 준다.
      style: joined == text || spacing == 0
          ? style
          : style!.copyWith(letterSpacing: spacing / 2),
    );
  }

  @override
  Widget build(BuildContext context) {
    final span = DalmWordText.span(data!, style);
    // [Text]를 한 겹 더 두지 않고 그 결과만 쓴다. 겹치면 같은 글이 둘로 잡힌다.
    return Text(
      span.text!,
      semanticsLabel: data,
      style: span.style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    ).build(context);
  }
}
