import 'package:dalm/features/match/data/providers/match_data_providers.dart';
import 'package:dalm/features/match/domain/entities/match_detail.dart';
import 'package:dalm/features/match/domain/repositories/match_repository.dart';
import 'package:dalm/features/postcard/data/providers/postcard_data_providers.dart';
import 'package:dalm/features/postcard/presentation/views/postcard_write_screen.dart';
import 'package:dalm/features/postcard/presentation/widgets/postcard_envelope.dart';
import 'package:dalm/features/postcard/presentation/widgets/postcard_letter.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // 안내가 몇 줄이 되는지는 실제 글꼴의 폭으로 봐야 한다.
  setUpAll(() async {
    for (final (family, file) in [
      ('Pretendard', 'Pretendard-Regular.otf'),
      ('MaruBuri', 'MaruBuri-Regular.otf'),
      ('GowunBatang', 'GowunBatang-Regular.ttf'),
    ]) {
      final loader = FontLoader(family)
        ..addFont(rootBundle.load('assets/fonts/$file'));
      await loader.load();
    }
  });

  testWidgets('본문 입력 중에는 글자 수만 갱신하고 사진 제공자를 유지한다', (tester) async {
    await _openComposer(tester);

    final photos = find.descendant(
      of: find.byType(PostcardLetterPhotos),
      matching: find.byType(Image),
    );
    final initial = [
      for (final photo in tester.widgetList<Image>(photos)) photo.image,
    ];
    expect(initial, hasLength(2));
    final message = find.byType(TextField);

    for (final (text, count) in [('안', 1), ('안녕', 2), ('안녕하', 3)]) {
      await tester.enterText(message, text);
      await tester.pump();

      expect(find.text('$count / 200'), findsOneWidget);
      expect([
        for (final photo in tester.widgetList<Image>(photos)) photo.image,
      ], initial);
    }
  });

  for (final (size, keyboard, textScale) in [
    (const Size(320, 568), 260.0, 1.0),
    (const Size(375, 667), 300.0, 1.0),
    (const Size(402, 874), 336.0, 1.0),
    (const Size(402, 874), 336.0, 2.0),
    (const Size(820, 1180), 400.0, 1.0),
  ]) {
    testWidgets('$size, 글씨 $textScale배에서 쓰는 글이 봉투와 키보드에 가리지 않는다', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _openComposer(tester, surface: size, partnerLanguage: 'ja');
      final field = find.byType(TextField);
      final notice = find.textContaining('일본어로 번역돼 전해져요');
      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(field).bottom,
        lessThanOrEqualTo(tester.getRect(notice).top),
      );
      expect(tester.getSize(field).height, greaterThanOrEqualTo(60));
      final before = tester.getRect(find.byType(PostcardLetterPhotos));

      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(field).bottom,
        lessThanOrEqualTo(size.height - keyboard),
      );
      expect(tester.getSize(field).height, greaterThanOrEqualTo(60));
      // 키보드가 올라오면 사진 쪽을 줄여 글 쓸 자리를 남긴다.
      expect(
        tester.getSize(find.byType(PostcardLetterPhotos)).height,
        lessThanOrEqualTo(before.height + .01),
      );
    });
  }

  for (final (language, textScale) in [
    ('ja', 2.75),
    ('en', 3.1),
    ('ko', 3.1),
  ]) {
    testWidgets('$language, 글씨 $textScale배에서 위쪽 보내기가 뒤로 가기를 덮지 않는다', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _openComposer(
        tester,
        surface: const Size(375, 667),
        locale: Locale(language),
      );
      await tester.enterText(find.byType(TextField), '보낼 엽서');
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final back = tester.getRect(find.byType(IconButton).first);
      final send = tester.getRect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byType(TextButton),
        ),
      );
      expect(send.left, greaterThanOrEqualTo(back.right));
    });
  }

  // 작은 화면에서 글씨를 키우면 글자 수가 다음 줄로 내려가 칸이 더 낮아진다.
  for (final (language, size, textScale) in [
    ('ko', const Size(320, 568), 1.353),
    ('en', const Size(320, 568), 1.353),
    ('ko', const Size(320, 568), 3.1),
    ('ko', const Size(1180, 820), 3.1),
  ]) {
    testWidgets('$language $size, 글씨 $textScale배에서 길게 써도 쓰는 곳이 보인다', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _openComposer(tester, surface: size, locale: Locale(language));
      await tester.tap(find.byType(TextField));
      tester.view
        ..padding = const FakeViewPadding(top: 20)
        ..viewPadding = const FakeViewPadding(top: 20)
        ..viewInsets = FakeViewPadding(bottom: size.width > 1000 ? 420 : 253);
      await tester.pumpAndSettle();
      final editable = tester
          .state<EditableTextState>(find.byType(EditableText))
          .renderEditable;
      final text = '나눠 준 순간을 오래 봤어요. ' * 13;
      for (var length = 1; length <= 200; length += 3) {
        tester.testTextInput.updateEditingValue(
          TextEditingValue(
            text: text.substring(0, length),
            selection: TextSelection.collapsed(offset: length),
          ),
        );
        await tester.pumpAndSettle();
        final caret = editable.localToGlobal(
          editable.getLocalRectForCaret(TextPosition(offset: length)).center,
        );
        final field = tester.getRect(find.byType(TextField));
        expect(caret.dy, inInclusiveRange(field.top, field.bottom));
        expect(field.bottom, lessThanOrEqualTo(size.height - 253));
      }
    });
  }

  for (final (language, size, textScale) in [
    ('ko', const Size(320, 693), 1.0),
    ('en', const Size(320, 693), 3.1),
    ('ja', const Size(320, 568), 1.3),
    ('ja', const Size(375, 667), 1.3),
    ('ko', const Size(402, 874), 1.3),
  ]) {
    testWidgets('$language $size, 글씨 $textScale배에서 안내가 봉투 파인 곳에 걸치지 않는다', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _openComposer(
        tester,
        surface: size,
        locale: Locale(language),
        partnerLanguage: language == 'ja' ? 'ko' : 'ja',
      );
      if (size.height == 693) {
        // 화면을 확대해 쓰는 노치 아이폰.
        const safe = FakeViewPadding(top: 47, bottom: 29);
        tester.view
          ..padding = safe
          ..viewPadding = safe;
        await tester.pumpAndSettle();
      }
      final envelope = tester.renderObject<RenderBox>(
        find.byType(PostcardEnvelopeFront),
      );
      // 앞주머니가 가장 깊이 파인 곳. 뾰족한 끝을 둥글려 122가 아니라 115까지 내려온다.
      final notch = envelope.localToGlobal(const Offset(171, 115)).dy;
      final l10n = lookupAppLocalizations(Locale(language));
      final notice = find.textContaining(l10n.postcardComposePrivacyTitle);
      expect(tester.getRect(notice).top, greaterThanOrEqualTo(notch));
      // 봉투를 키워도 아래로 배경이 비치지 않는다.
      expect(
        envelope.localToGlobal(const Offset(0, 236)).dy,
        greaterThanOrEqualTo(size.height),
      );
    });
  }

  testWidgets('외장 키보드의 단축키 줄만 있으면 아래 버튼을 그 위에 그대로 둔다', (tester) async {
    await _openComposer(tester, surface: const Size(820, 1180));
    await tester.enterText(find.byType(TextField), '보낼 엽서');
    tester.view.viewInsets = const FakeViewPadding(bottom: 55);
    await tester.pumpAndSettle();
    final button = find.byType(FilledButton);
    expect(tester.getRect(button).bottom, lessThanOrEqualTo(1180 - 55));
    expect(button.hitTestable(), findsOneWidget);
    for (final opacity in tester.widgetList<Opacity>(
      find.ancestor(of: button, matching: find.byType(Opacity)),
    )) {
      expect(opacity.opacity, 1);
    }
    expect(find.text('보내기'), findsNothing);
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
    expect(find.textContaining('상대에게는 일본어로 번역돼 전해져요.'), findsOneWidget);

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
  Locale? locale,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = surface;
  addTearDown(tester.view.reset);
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
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: locale == null
            ? null
            : AppLocalizations.localizationsDelegates,
        supportedLocales: locale == null
            ? const [Locale('en', 'US')]
            : dalmSupportedLocales,
        home: const PostcardWriteScreen(matchId: 'match-1'),
      ),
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
