import 'package:dalm/features/safety/presentation/widgets/safety_category_tabs.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final language in ['ko', 'en', 'ja']) {
    testWidgets('$language: 폭 360에서 글자를 두 배로 키워도 두 탭을 모두 누를 수 있다', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 780);
      addTearDown(tester.view.reset);
      final selected = <int>[];
      final l10n = lookupAppLocalizations(Locale(language));

      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: Scaffold(
            body: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                SafetyCategoryTabs(
                  selectedIndex: 0,
                  onSelected: selected.add,
                  momentCount: 128,
                  postcardCount: 64,
                ),
              ],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);

      await tester.tap(find.text(l10n.safetyHiddenTabMoments(128)));
      await tester.tap(find.text(l10n.safetyHiddenTabPostcards(64)));
      expect(selected, [0, 1]);
    });
  }

  testWidgets('보통 글자 크기에서는 두 탭이 한 줄에 있다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SafetyCategoryTabs(
            selectedIndex: 0,
            onSelected: (_) {},
            momentCount: 3,
            postcardCount: 2,
          ),
        ),
      ),
    );
    expect(
      tester.getTopLeft(find.text('숨긴 순간 3')).dy,
      tester.getTopLeft(find.text('숨긴 엽서 2')).dy,
    );
  });
}
