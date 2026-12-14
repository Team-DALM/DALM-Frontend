import 'dart:convert';
import 'dart:io';

import 'package:dalm/app/app.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _arb(String locale) =>
    jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  group('언어 고르기', () {
    test('지원하는 언어는 그대로, 그 밖은 영어', () {
      Locale pick(List<Locale>? preferred) =>
          DalmL10n.resolveList(preferred, dalmSupportedLocales);

      expect(pick([const Locale('ko', 'KR')]), const Locale('ko'));
      expect(pick([const Locale('ja', 'JP')]), const Locale('ja'));
      expect(pick([const Locale('en', 'GB')]), const Locale('en'));
      expect(pick([const Locale('fr', 'FR')]), const Locale('en'));
      expect(pick(null), const Locale('en'));
      // 첫 선호 언어를 지원하지 않으면 다음 선호 언어를 본다.
      expect(
        pick([const Locale('fr'), const Locale('ja'), const Locale('ko')]),
        const Locale('ja'),
      );
      expect(
        DalmL10n.resolve(const Locale('ko'), dalmSupportedLocales),
        const Locale('ko'),
      );
    });
  });

  group('문구 파일', () {
    final ko = _arb('ko');
    final keys = ko.keys.where((key) => !key.startsWith('@')).toList();
    final hangul = RegExp('[가-힣]');

    for (final locale in ['en', 'ja']) {
      test('$locale: 한국어와 같은 키를 모두 번역하고 자리 표시를 지킨다', () {
        final other = _arb(locale);
        final otherKeys = other.keys.where((key) => !key.startsWith('@'));
        expect(otherKeys.toSet(), keys.toSet());

        for (final key in keys) {
          final value = other[key] as String;
          expect(hangul.hasMatch(value), isFalse, reason: '$locale $key');
          final meta = ko['@$key'] as Map<String, dynamic>?;
          final placeholders =
              (meta?['placeholders'] as Map<String, dynamic>?)?.keys ??
              const <String>[];
          for (final name in placeholders) {
            expect(
              RegExp('\\{$name\\b').hasMatch(value),
              isTrue,
              reason: '$locale $key: {$name}',
            );
          }
        }
      });
    }
  });

  group('앱 언어', () {
    for (final (locale, caption) in [
      (const Locale('en', 'US'), 'Two different days,\nalike for a moment.'),
      (const Locale('ja', 'JP'), 'それぞれ違う一日が、\nひととき似ていました。'),
      (const Locale('de', 'DE'), 'Two different days,\nalike for a moment.'),
    ]) {
      testWidgets('기기 언어가 $locale이면 시작 화면과 화면 밖 문구가 그 언어다', (tester) async {
        tester.platformDispatcher.localeTestValue = locale;
        tester.platformDispatcher.localesTestValue = [locale];

        await tester.pumpWidget(const ProviderScope(child: DalmApp()));

        expect(find.text(caption), findsOneWidget);
        final expected = locale.languageCode == 'ja' ? 'ja' : 'en';
        expect(DalmL10n.current.localeName, expected);
        await tester.pump(const Duration(seconds: 3));
      });
    }
  });
}
