import 'package:dalm/core/formatters/keep_words.dart';
import 'package:dalm/core/widgets/dalm_word_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('한글이 든 낱말만 잇고 띄어쓰기와 줄바꿈, 다른 언어는 그대로 둔다', () {
    expect(keepWords('두 사진'), '두 사\u2060진');
    expect(keepWords('첫 줄\n둘째'), '첫 줄\n둘\u2060째');
    expect(keepWords('4:5로'), '4\u2060:\u20605\u2060로');
    expect(keepWords('two photos'), 'two photos');
    expect(keepWords('二枚の写真'), '二枚の写真');
    // 합쳐진 그림 글자는 쪼개지 않는다.
    expect(keepWords('👨‍👩‍👧가족'), '👨‍👩‍👧\u2060가\u2060족');
  });

  const text = '카메라 권한이 꺼져 있어서 설정에서 켜면 촬영할 수 있어요.';

  testWidgets('좁은 자리에서도 낱말 가운데에서 줄이 바뀌지 않는다', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(
            width: 110,
            child: DalmWordText(text, style: TextStyle(fontSize: 16)),
          ),
        ),
      ),
    );
    final paragraph = tester.renderObject<RenderParagraph>(
      find.byType(RichText),
    );
    final drawn = paragraph.text.toPlainText();
    final starts = <int>{};
    var y = -1.0;
    for (var i = 0; i < drawn.length; i++) {
      final boxes = paragraph.getBoxesForSelection(
        TextSelection(baseOffset: i, extentOffset: i + 1),
      );
      if (boxes.isEmpty || boxes.first.toRect().width == 0) continue;
      if (boxes.first.top > y) {
        y = boxes.first.top;
        starts.add(i);
      }
    }
    expect(starts.length, greaterThan(2));
    for (final start in starts.where((start) => start > 0)) {
      expect(drawn.substring(start - 1, start), matches(RegExp(r'\s')));
    }
  });

  testWidgets('화면 읽기와 테스트에는 원래 글이 하나로 보인다', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        home: Column(children: [DalmWordText(text), DalmWordText('Two days')]),
      ),
    );
    expect(find.text(text), findsOneWidget);
    expect(find.text('Two days'), findsOneWidget);
    expect(find.bySemanticsLabel(text), findsOneWidget);
    handle.dispose();
  });
}
