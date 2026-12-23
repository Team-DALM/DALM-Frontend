import 'package:flutter/widgets.dart' show StringCharacters;

/// 한글은 낱말 중간에서도 줄이 바뀐다. 한글이 든 낱말의 글자 사이를 보이지 않는
/// '붙임' 문자로 이어, 띄어쓴 자리에서만 줄이 바뀌게 한다.
///
/// 한글이 없는 낱말은 건드리지 않으므로 영어와 일본어는 그대로다.
/// 화면 읽기에는 원래 글을 넘겨야 한다(`DalmWordText`가 대신 해 준다).
String keepWords(String text) => text.replaceAllMapped(
  _wordWithHangul,
  (word) => word[0]!.characters.join('\u2060'),
);

final _wordWithHangul = RegExp(r'\S*[가-힣]\S*');
