import 'dart:async';

import 'package:dalm/app/app.dart';
import 'package:dalm/app/router/app_router.dart';
import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/core/storage/token_storage_provider.dart';
import 'package:dalm/features/home/data/providers/home_data_providers.dart';
import 'package:dalm/features/home/domain/entities/home_overview.dart';
import 'package:dalm/features/home/domain/entities/home_recent_match.dart';
import 'package:dalm/features/home/domain/entities/home_searching_moment.dart';
import 'package:dalm/features/home/domain/entities/home_today_photo.dart';
import 'package:dalm/features/home/domain/repositories/home_repository.dart';
import 'package:dalm/features/home/presentation/view_models/home_view_model.dart';
import 'package:dalm/features/notification/presentation/providers/unread_notification_count_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('받지 못한 구역', () {
    test('마지막으로 받은 내용이 있으면 그대로 두고, 없으면 실패로 남긴다', () {
      final previous = _overview(
        todayTitle: '아침 바다',
        failed: {HomeSection.recentMatch},
      );
      final merged = _failedOverview().keepingLoadedFrom(previous);

      expect(merged.todayPhoto, same(previous.todayPhoto));
      expect(merged.searchingMoments, same(previous.searchingMoments));
      expect(merged.failedSections, {HomeSection.recentMatch});
    });

    test('새로 받은 구역은 비어 있어도 새 내용을 쓴다', () {
      final merged = _overview(failed: {HomeSection.searching})
          .keepingLoadedFrom(_overview(todayTitle: '아침 바다', match: true));

      expect(merged.todayPhoto, isNull);
      expect(merged.recentMatch, isNull);
      expect(merged.searchingMoments, isNotEmpty);
      expect(merged.failedSections, isEmpty);
    });

    test('한국 날짜가 바뀌었으면 어제 사진을 오늘 사진으로 남기지 않는다', () {
      // 한국 시간 12월 22일 23시 30분에 올린 사진.
      final previous = _overview(
        todayTitle: '늦은 밤',
        registeredAt: DateTime.utc(2026, 12, 22, 14, 30),
      );
      final failed = _failedOverview();
      expect(
        failed
            .keepingLoadedFrom(
              previous,
              now: DateTime.utc(2026, 12, 22, 14, 59),
            )
            .todayPhoto,
        isNotNull,
      );
      final nextDay = failed.keepingLoadedFrom(
        previous,
        now: DateTime.utc(2026, 12, 22, 15),
      );
      expect(nextDay.todayPhoto, isNull);
      expect(nextDay.failedSections, {HomeSection.today});
    });
  });

  group('HomeViewModel.refresh', () {
    test('다시 받지 못하면 보여 주던 내용을 두고 false를 돌려준다', () async {
      final repository = _Repository()..result = _overview(todayTitle: '아침 바다');
      final container = ProviderContainer.test(
        overrides: [homeRepositoryProvider.overrideWithValue(repository)],
      );
      await container.read(homeViewModelProvider.future);
      final notifier = container.read(homeViewModelProvider.notifier);

      repository.result = _failedOverview();
      expect(await notifier.refresh(), isFalse);
      var home = container.read(homeViewModelProvider).requireValue;
      expect(home.todayPhoto?.aiTitle, '아침 바다');
      expect(home.failedSections, isEmpty);

      repository.result = _overview(todayTitle: '저녁 바다');
      expect(await notifier.refresh(), isTrue);
      home = container.read(homeViewModelProvider).requireValue;
      expect(home.todayPhoto?.aiTitle, '저녁 바다');
    });

    test('이미 다시 받는 중이면 그 결과를 함께 기다린다', () async {
      final repository = _Repository()..result = _overview();
      final container = ProviderContainer.test(
        overrides: [homeRepositoryProvider.overrideWithValue(repository)],
      );
      await container.read(homeViewModelProvider.future);
      final notifier = container.read(homeViewModelProvider.notifier);
      repository.result = _failedOverview();
      final results = await Future.wait([
        notifier.refresh(),
        notifier.refresh(),
      ]);
      expect(results, [false, false]);
      expect(repository.requests, 2);
    });

    test('계정이 바뀌면 받지 못해도 앞 사람의 내용을 보여 주지 않는다', () async {
      final first = _Repository()..result = _overview(todayTitle: '앞 사람의 바다');
      final second = _Repository()..result = _failedOverview();
      final container = ProviderContainer.test(
        overrides: [
          homeRepositoryProvider.overrideWith(
            (ref) => ref.watch(accountSessionProvider) == 0 ? first : second,
          ),
        ],
      );
      container.listen(homeViewModelProvider, (_, _) {});
      await container.read(homeViewModelProvider.future);

      // 앞 사람의 조회가 끝나기 전에 계정이 바뀐 경우까지 본다.
      final pending = first.block();
      final stale = container.read(homeViewModelProvider.notifier).refresh();
      container.read(accountSessionProvider.notifier).reset();
      final home = await container.read(homeViewModelProvider.future);
      pending.complete();
      await stale;
      expect(home.todayPhoto, isNull);
      expect(home.failedSections, HomeSection.values.toSet());

      await container.read(homeViewModelProvider.notifier).refresh();
      final refreshed = container.read(homeViewModelProvider).requireValue;
      expect(refreshed.todayPhoto, isNull);
      expect(refreshed.failedSections, HomeSection.values.toSet());
    });
  });

  testWidgets('앱으로 돌아와 다시 받지 못해도 홈 내용이 남고, 당겼을 때만 알린다', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final repository = _Repository()..result = _overview(todayTitle: '아침 바다');
    final container = ProviderContainer.test(
      overrides: [
        appInitialLocationProvider.overrideWithValue(AppRoutes.home),
        homeRepositoryProvider.overrideWithValue(repository),
        unreadNotificationCountProvider.overrideWithBuild((_, _) async => 0),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const DalmApp()),
    );
    await tester.pumpAndSettle();
    expect(find.text('아침 바다'), findsOneWidget);

    repository.result = _failedOverview();
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(repository.requests, 2);
    expect(find.text('아침 바다'), findsOneWidget);
    expect(find.text('오늘의 사진을 불러오지 못했어요.'), findsNothing);
    expect(find.text('새로 불러오지 못했어요.'), findsNothing);

    await tester.drag(find.byType(ListView).first, const Offset(0, 500));
    await tester.pumpAndSettle();
    expect(repository.requests, 3);
    expect(find.text('아침 바다'), findsOneWidget);
    expect(find.text('새로 불러오지 못했어요.'), findsOneWidget);
  });
}

HomeOverview _overview({
  String? todayTitle,
  DateTime? registeredAt,
  bool match = false,
  Set<HomeSection> failed = const {},
}) {
  final now = DateTime.now();
  return HomeOverview(
    canRegister: todayTitle == null,
    todayPhoto: todayTitle == null
        ? null
        : HomeTodayPhoto(
            id: 'today',
            imageUrl: 'https://example.com/today',
            status: HomeTodayPhotoStatus.searching,
            registeredAt: registeredAt ?? now,
            aiTitle: todayTitle,
          ),
    searchingMoments: failed.contains(HomeSection.searching)
        ? const []
        : [
            HomeSearchingMoment(
              id: 'searching',
              imageUrl: 'https://example.com/searching',
              aiTitle: '비 그친 골목',
              registeredAt: now.subtract(const Duration(days: 2)),
              searchExpiresAt: null,
              remainingDays: 5,
            ),
          ],
    recentMatch: match
        ? HomeRecentMatch(
            matchId: 'match',
            myPhotoId: 'mine',
            myImageUrl: 'https://example.com/mine',
            partnerImageUrl: 'https://example.com/partner',
            aiTitle: '같은 하늘',
            matchedAt: now,
          )
        : null,
    unviewedMatchCount: match ? 1 : 0,
    failedSections: failed,
  );
}

HomeOverview _failedOverview() => HomeOverview(
  canRegister: false,
  todayPhoto: null,
  searchingMoments: const [],
  recentMatch: null,
  unviewedMatchCount: 0,
  failedSections: HomeSection.values.toSet(),
);

final class _Repository implements HomeRepository {
  late HomeOverview result;
  int requests = 0;
  Completer<void>? _blocked;

  Completer<void> block() => _blocked = Completer<void>();

  @override
  Future<HomeOverview> getHomeOverview() async {
    requests++;
    final response = result;
    await _blocked?.future;
    return response;
  }
}
