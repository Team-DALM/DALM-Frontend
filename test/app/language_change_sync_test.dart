import 'package:dalm/app/language_change_sync.dart';
import 'package:dalm/features/moment/data/providers/moment_data_providers.dart';
import 'package:dalm/features/moment/domain/entities/monthly_moment_summary.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('언어가 바뀔 때만 알리고, 처음 그리거나 같은 언어면 알리지 않는다', (tester) async {
    var changes = 0;
    Widget app(Locale locale) => ProviderScope(
      child: MaterialApp(
        locale: locale,
        supportedLocales: dalmSupportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) =>
            LanguageChangeSync(onChanged: (_) => changes++, child: child!),
        home: const SizedBox(),
      ),
    );

    await tester.pumpWidget(app(const Locale('ko')));
    await tester.pumpWidget(app(const Locale('ko')));
    await tester.pump();
    expect(changes, 0);

    await tester.pumpWidget(app(const Locale('ja')));
    await tester.pump();
    expect(changes, 1);
  });

  testWidgets('언어가 바뀌면 받아 둔 서버 문구 데이터를 다시 불러온다', (tester) async {
    var fetches = 0;
    final container = ProviderContainer(
      overrides: [
        currentMonthMomentSummaryProvider.overrideWith((ref) async {
          fetches++;
          return const MonthlyMomentSummary(
            month: '2026-12',
            photoCount: 0,
            analyzedPhotoCount: 0,
            registrationHours: {},
            featureCounts: {},
          );
        }),
      ],
    );
    addTearDown(container.dispose);
    // 나 탭처럼 화면 밖에서도 이 데이터를 계속 듣고 있는 상태.
    final subscription = container.listen(
      currentMonthMomentSummaryProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);

    Widget app(Locale locale) => UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: locale,
        supportedLocales: dalmSupportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) => LanguageChangeSync(child: child!),
        home: const SizedBox(),
      ),
    );

    await tester.pumpWidget(app(const Locale('ko')));
    await tester.pump();
    expect(fetches, 1);

    await tester.pumpWidget(app(const Locale('en')));
    await tester.pump();
    await tester.pump();
    expect(fetches, 2);
  });
}
