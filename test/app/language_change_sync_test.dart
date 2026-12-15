import 'package:dalm/app/language_change_sync.dart';
import 'package:dalm/features/match/data/providers/match_data_providers.dart';
import 'package:dalm/features/match/domain/entities/match_detail.dart';
import 'package:dalm/features/match/domain/repositories/match_repository.dart';
import 'package:dalm/features/match/presentation/view_models/match_detail_view_model.dart';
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
    final matches = _CountingMatchRepository();
    final container = ProviderContainer(
      overrides: [
        matchRepositoryProvider.overrideWithValue(matches),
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
    // 순간 탭 카드처럼 매칭 상세를 계속 듣고 있는 상태.
    final matchSubscription = container.listen(
      matchDetailViewModelProvider('match-1'),
      (_, _) {},
    );
    addTearDown(matchSubscription.close);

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
    expect(matches.fetches, 1);

    await tester.pumpWidget(app(const Locale('en')));
    await tester.pump();
    await tester.pump();
    expect(fetches, 2);
    expect(matches.fetches, 2);
  });
}

final class _CountingMatchRepository implements MatchRepository {
  var fetches = 0;

  @override
  Future<MatchDetail> getMatchDetail(String matchId) async {
    fetches++;
    return MatchDetail.preview(
      id: matchId,
      myPhotoId: 'photo-1',
      myImageUrl: 'https://example.com/my.jpg',
      partnerImageUrl: 'https://example.com/partner.jpg',
      similarityScores: const {},
      explanation: '',
      matchedAt: DateTime(2026, 12, 15),
      postcardPermission: PostcardPermission.values.first,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
