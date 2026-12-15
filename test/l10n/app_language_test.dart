import 'package:dalm/app/app.dart';
import 'package:dalm/l10n/app_language.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('언어 설정 저장', () {
    test('저장해 둔 언어를 읽고, 모르는 값이면 기기 언어를 따른다', () async {
      SharedPreferences.setMockInitialValues({
        AppLanguagePreferences.key: 'ja',
      });
      await AppLanguagePreferences.load();
      expect(AppLanguagePreferences.initial, AppLanguage.ja);

      SharedPreferences.setMockInitialValues({
        AppLanguagePreferences.key: 'fr',
      });
      await AppLanguagePreferences.load();
      expect(AppLanguagePreferences.initial, AppLanguage.system);
    });

    test('기기 설정 따르기로 돌리면 저장한 값을 지운다', () async {
      SharedPreferences.setMockInitialValues({});
      await AppLanguagePreferences.save(AppLanguage.en);
      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getString(AppLanguagePreferences.key), 'en');

      await AppLanguagePreferences.save(AppLanguage.system);
      expect(preferences.containsKey(AppLanguagePreferences.key), isFalse);
    });
  });

  group('앱 언어 고르기', () {
    testWidgets('고른 언어가 기기 언어보다 앞서고, 바꾸면 바로 그 언어로 그린다', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.platformDispatcher.localeTestValue = const Locale('en', 'US');
      tester.platformDispatcher.localesTestValue = const [Locale('en', 'US')];
      AppLanguagePreferences.initial = AppLanguage.ja;

      await tester.pumpWidget(const ProviderScope(child: DalmApp()));
      expect(find.text('それぞれ違う一日が、\nひととき似ていました。'), findsOneWidget);
      expect(DalmL10n.current.localeName, 'ja');

      final container = ProviderScope.containerOf(
        tester.element(find.byType(DalmApp)),
      );
      await container.read(appLanguageProvider.notifier).select(AppLanguage.ko);
      await tester.pump();
      expect(find.text('서로 다른 하루가\n잠시 서로를 닮았어요.'), findsOneWidget);
      expect(DalmL10n.current.localeName, 'ko');

      // 기기 설정 따르기로 돌리면 기기 언어(영어)를 따른다.
      await container
          .read(appLanguageProvider.notifier)
          .select(AppLanguage.system);
      await tester.pump();
      expect(
        find.text('Two different days,\nalike for a moment.'),
        findsOneWidget,
      );
      expect(DalmL10n.current.localeName, 'en');
      await tester.pump(const Duration(seconds: 3));
    });
  });
}
