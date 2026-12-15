import 'package:dalm/core/widgets/dalm_photo_pair.dart';
import 'package:dalm/features/match/data/providers/match_data_providers.dart';
import 'package:dalm/features/match/domain/entities/match_detail.dart';
import 'package:dalm/features/match/domain/repositories/match_repository.dart';
import 'package:dalm/features/postcard/data/providers/postcard_data_providers.dart';
import 'package:dalm/features/postcard/presentation/views/postcard_write_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('본문 입력 중에는 글자 수만 갱신하고 사진 제공자를 유지한다', (tester) async {
    await _openComposer(tester);

    final photos = find.byType(DalmPhotoPair);
    final initialPhotos = tester.widget<DalmPhotoPair>(photos);
    final message = find.byType(TextField);

    for (final (text, count) in [('안', 1), ('안녕', 2), ('안녕하', 3)]) {
      await tester.enterText(message, text);
      await tester.pump();

      expect(find.text('$count / 200'), findsOneWidget);
      final updatedPhotos = tester.widget<DalmPhotoPair>(photos);
      expect(updatedPhotos.leftImage, same(initialPhotos.leftImage));
      expect(updatedPhotos.rightImage, same(initialPhotos.rightImage));
    }
  });

  testWidgets('사진은 주고받은 엽서 화면과 같은 크기로 보인다', (tester) async {
    // 17 Pro 폭. 주고받은 엽서 화면도 같은 폭에서 같은 크기다(postcard_archive_test).
    await _openComposer(tester, surface: const Size(402, 874));

    final frames = find.descendant(
      of: find.byType(DalmPhotoPair),
      matching: find.byType(AspectRatio),
    );
    expect(frames, findsNWidgets(2));
    for (final frame in [frames.first, frames.last]) {
      expect(tester.getSize(frame).width, closeTo(155, 0.01));
      expect(tester.getSize(frame).height, closeTo(155 * 4 / 3, 0.01));
    }
  });

  testWidgets('키보드 완료는 입력 내용을 유지하고 키보드만 닫는다', (tester) async {
    await _openComposer(tester);

    final message = find.byType(TextField);
    await tester.enterText(message, '엽서 본문');
    await tester.pump();
    final editor = tester.widget<EditableText>(find.byType(EditableText));
    expect(editor.textInputAction, TextInputAction.done);
    expect(editor.focusNode.hasFocus, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(editor.focusNode.hasFocus, isFalse);
    expect(tester.testTextInput.isVisible, isFalse);
    expect(editor.controller.text, '엽서 본문');
    expect(find.text('엽서 쓰기'), findsOneWidget);
  });

  testWidgets('상대 언어가 화면 언어와 다를 때만 번역돼 전해진다고 알린다', (tester) async {
    await _openComposer(tester, partnerLanguage: 'ja');
    expect(find.text('상대에게는 일본어로 번역돼 전해져요.'), findsOneWidget);

    for (final language in ['ko', null]) {
      // 이전 화면의 ProviderScope를 버리고 새 상대 언어로 다시 연다.
      await tester.pumpWidget(const SizedBox());
      await _openComposer(tester, partnerLanguage: language);
      expect(find.textContaining('번역돼 전해져요'), findsNothing);
    }
  });
}

Future<void> _openComposer(
  WidgetTester tester, {
  String? partnerLanguage,
  Size surface = const Size(420, 900),
}) async {
  await tester.binding.setSurfaceSize(surface);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        matchRepositoryProvider.overrideWithValue(
          _PreviewMatchRepository(partnerLanguage),
        ),
        postcardRepositoryProvider.overrideWith((ref) {
          fail('키보드 동작에서 엽서 발송을 요청하면 안 됩니다.');
        }),
      ],
      child: const MaterialApp(home: PostcardWriteScreen(matchId: 'match-1')),
    ),
  );
  await tester.pumpAndSettle();
}

final class _PreviewMatchRepository implements MatchRepository {
  _PreviewMatchRepository([this.partnerLanguage]);

  final String? partnerLanguage;

  @override
  Future<MatchDetail> getMatchDetail(String matchId) async {
    return MatchDetail.preview(
      id: matchId,
      myPhotoId: 'photo-1',
      myImageUrl: 'https://example.com/mine.jpg',
      partnerImageUrl: 'https://example.com/partner.jpg',
      matchedAt: DateTime.utc(2026, 12, 7),
      explanation: '',
      postcardPermission: PostcardPermission.canSend,
      partnerLanguage: partnerLanguage,
    );
  }
}
