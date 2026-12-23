import 'dart:convert';

import 'package:dalm/features/postcard/data/postcard_draft_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('초안을 매칭마다 하나씩 두고 빈 글이면 지운다', () async {
    await PostcardDraftPreferences.save('match-1', '첫 글');
    await PostcardDraftPreferences.save('match-2', '다른 글');
    await PostcardDraftPreferences.save('match-1', '고친 글');

    expect((await PostcardDraftPreferences.read('match-1'))?.text, '고친 글');
    expect((await PostcardDraftPreferences.read('match-2'))?.text, '다른 글');

    await PostcardDraftPreferences.save('match-1', '  \n');
    expect(await PostcardDraftPreferences.read('match-1'), isNull);
    expect((await PostcardDraftPreferences.read('match-2'))?.text, '다른 글');
  });

  test('글을 고쳐도 마지막으로 보내기를 시도한 글과 키는 남는다', () async {
    final attempt = (
      content: '보낸 글',
      key: 'key-1',
      at: DateTime.fromMillisecondsSinceEpoch(1000),
    );
    await PostcardDraftPreferences.save('match-1', '보낸 글', attempt: attempt);
    await PostcardDraftPreferences.save('match-1', '고친 글');

    final draft = await PostcardDraftPreferences.read('match-1');
    expect(draft?.text, '고친 글');
    expect(draft?.attempt, attempt);
  });

  test('최근 20개만 남긴다', () async {
    final now = DateTime.now().millisecondsSinceEpoch;
    SharedPreferences.setMockInitialValues({
      PostcardDraftPreferences.key: jsonEncode({
        for (var i = 0; i < PostcardDraftPreferences.maxCount; i++)
          'match-$i': {'text': '글 $i', 'saved_at': now - 1000 - i},
      }),
    });

    await PostcardDraftPreferences.save('match-new', '새 글');

    expect((await PostcardDraftPreferences.read('match-new'))?.text, '새 글');
    expect((await PostcardDraftPreferences.read('match-18'))?.text, '글 18');
    expect(await PostcardDraftPreferences.read('match-19'), isNull);
  });

  test('30일이 지난 초안은 버린다', () async {
    final now = DateTime.now();
    int daysAgo(int days) =>
        now.subtract(Duration(days: days)).millisecondsSinceEpoch;
    SharedPreferences.setMockInitialValues({
      PostcardDraftPreferences.key: jsonEncode({
        'old': {'text': '오래된 글', 'saved_at': daysAgo(31)},
        'recent': {'text': '남은 글', 'saved_at': daysAgo(29)},
      }),
    });

    expect(await PostcardDraftPreferences.read('old'), isNull);
    expect((await PostcardDraftPreferences.read('recent'))?.text, '남은 글');

    await PostcardDraftPreferences.save('match-1', '새 글');
    final preferences = await SharedPreferences.getInstance();
    final stored = jsonDecode(
      preferences.getString(PostcardDraftPreferences.key)!,
    );
    expect((stored as Map).keys, unorderedEquals(['match-1', 'recent']));
  });

  test('모두 지우면 저장한 값이 남지 않는다', () async {
    await PostcardDraftPreferences.save('match-1', '첫 글');
    await PostcardDraftPreferences.save('match-2', '다른 글');

    await PostcardDraftPreferences.clear();

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.containsKey(PostcardDraftPreferences.key), isFalse);
  });

  test('읽을 수 없는 값이 있어도 새 초안을 저장한다', () async {
    SharedPreferences.setMockInitialValues({
      PostcardDraftPreferences.key: '{깨진 값',
    });

    expect(await PostcardDraftPreferences.read('match-1'), isNull);
    await PostcardDraftPreferences.save('match-1', '새 글');
    expect((await PostcardDraftPreferences.read('match-1'))?.text, '새 글');
  });
}
