import 'package:dalm/core/widgets/dalm_loading_skeleton.dart';

import 'dart:async';

import 'package:dalm/core/widgets/dalm_progress_indicator.dart';
import 'package:dalm/features/moment/data/providers/moment_data_providers.dart';
import 'package:dalm/features/moment/domain/entities/moment_page.dart';
import 'package:dalm/features/moment/domain/entities/moment_status.dart';
import 'package:dalm/features/moment/domain/entities/moment_summary.dart';
import 'package:dalm/features/moment/domain/entities/moment_management.dart';
import 'package:dalm/features/moment/domain/repositories/moment_management_repository.dart';
import 'package:dalm/features/moment/domain/repositories/moment_repository.dart';
import 'package:dalm/features/moment/presentation/pages/moment_detail_page.dart';
import 'package:dalm/features/moment/presentation/routes/moment_routes.dart';
import 'package:dalm/features/moment/presentation/view_models/moment_detail_view_model.dart';
import 'package:dalm/features/moment/presentation/view_models/moment_list_view_model.dart';
import 'package:dalm/features/moment/presentation/widgets/moment_detail_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('탐색 중 상세는 어두운 바탕에 사진을 깔고 일별 진행 표시를 쓴다', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 812);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final repository = _Repository();
    await _pump(tester, repository);
    expect(find.byType(MomentDetailContent), findsOneWidget);
    expect(find.text('8월 3일 21:17 · 탐색 중 4일째'), findsOneWidget);
    expect(find.text('비가 그친 골목의 빛을\n닮은 장면을 찾고 있어요.'), findsOneWidget);
    final progress = tester.widget<DalmProgressIndicator>(
      find.byType(DalmProgressIndicator),
    );
    expect(progress.currentDay, 4);
    expect(progress.showDayLabels, isTrue);
    expect(progress.onDark, isTrue);
    expect(find.text('1일째'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('구도 · 빛 · 분위기 비교 중'), 100);
    expect(find.text('최근 7일'), findsOneWidget);
    expect(find.text('사진의 촬영 정보는 상대에게 공개되지 않아요.'), findsOneWidget);
    expect(repository.calls, [(MomentStatus.searching, null)]);
    await tester.tap(find.byTooltip('더보기'));
    await tester.pumpAndSettle();
    expect(find.text('탐색 중인 사진 관리'), findsOneWidget);
    expect(find.text('탐색 중단 및 사진 삭제'), findsOneWidget);
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    expect(find.text('탐색 중인 사진 관리'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('실패 후 재시도하면 상세를 다시 조회한다', (tester) async {
    final repository = _Repository()..fail = true;
    await _pump(tester, repository);
    expect(find.text('순간을 불러오지 못했어요.'), findsOneWidget);
    repository.fail = false;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(find.text('8월 3일 21:17 · 탐색 중 4일째'), findsOneWidget);
    expect(repository.calls.length, 2);
  });

  for (final textScale in [1.0, 1.6]) {
    testWidgets('탐색 종료 상세에 완료 진행 표시와 보관 안내를 표시한다 ($textScale)', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(375, 812);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await _pump(tester, _Repository()..expired = true, textScale: textScale);
      const meta = '8월 3일 21:17 · 지나간 순간 · 7일 탐색';
      expect(find.text(meta), findsOneWidget);
      expect(find.text('이번에는 평행한 순간을\n만나지 못했어요.'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text(meta)).dy,
        lessThan(tester.getTopLeft(find.text('이번에는 평행한 순간을\n만나지 못했어요.')).dy),
      );
      await tester.scrollUntilVisible(find.text('순간들의 지나간 순간에 보관됐어요.'), 150);
      final progress = tester.widget<DalmProgressIndicator>(
        find.byType(DalmProgressIndicator),
      );
      expect(progress.isComplete, isTrue);
      expect(progress.currentDay, 7);
      expect(find.text('7일째 · 종료'), findsOneWidget);
      expect(find.text('매칭되지 않음'), findsOneWidget);
      expect(find.text('그래도 이 장면은 당신의 하루로 남아 있어요.'), findsOneWidget);
      expect(find.text('구도 · 빛 · 분위기 비교 중'), findsNothing);
      expect(tester.takeException(), isNull);
      expect(find.text('탐색 상세'), findsNothing);
    });
  }

  testWidgets('지나간 순간 카드에서 탐색 종료 상세로 이동한다', (tester) async {
    final router = GoRouter(
      initialLocation: '/moments',
      routes: [...momentShellRoutes, ...momentRootRoutes],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          momentRepositoryProvider.overrideWithValue(
            _Repository()..expired = true,
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('browse-expired')));
    await tester.tap(find.byKey(const ValueKey('browse-expired')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('photo-1')));
    await tester.pumpAndSettle();
    expect(find.textContaining('지나간 순간 · 7일 탐색'), findsOneWidget);
    expect(find.text('이번에는 평행한 순간을\n만나지 못했어요.'), findsOneWidget);
    await tester.tap(find.byTooltip('뒤로 가기'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('photo-1')), findsOneWidget);
  });

  testWidgets('순간들은 제목 없이 다음 페이지까지 포함한 탭 개수를 표시한다', (tester) async {
    final router = GoRouter(
      initialLocation: '/moments',
      routes: [...momentShellRoutes, ...momentRootRoutes],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          momentRepositoryProvider.overrideWithValue(_PaginatedRepository()),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('탐색 중 2'), findsOneWidget);
    expect(find.text('발견 0'), findsOneWidget);
    expect(find.text('지나간 순간 0'), findsOneWidget);

    expect(find.text('DALM'), findsNothing);
    expect(find.text('순간들'), findsOneWidget);
    expect(find.textContaining('MOMENTS'), findsNothing);
    expect(find.byTooltip('알림'), findsNothing);
    expect(find.text('나의 기록'), findsNothing);
  });

  testWidgets('연월 선택 창은 조회 없이 열리고 모두 보기와 뒤로 가기에서 기간을 유지한다', (tester) async {
    final repository = _Repository();
    final router = GoRouter(
      initialLocation: '/moments',
      routes: [...momentShellRoutes, ...momentRootRoutes],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [momentRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    final before = repository.calls.length;
    await tester.tap(find.text('전체 기간'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('이전 연도'));
    await tester.pumpAndSettle();
    expect(repository.calls.length, before);
    final year = DateTime.now().toUtc().add(const Duration(hours: 9)).year - 1;
    await tester.tap(find.byKey(ValueKey('$year-08')));
    await tester.pumpAndSettle();
    expect(
      repository.months.skip(before),
      orderedEquals(List.filled(3, '$year-08')),
    );
    await tester.tap(find.byKey(const ValueKey('browse-searching')));
    await tester.pumpAndSettle();
    expect(find.text('$year년 8월'), findsOneWidget);
    // 들어온 구역만 보이고 다른 구역으로 가는 탭은 없다.
    expect(find.byType(TabBar), findsNothing);
    expect(find.byKey(const Key('moment-browse-close')), findsOneWidget);
    expect(find.textContaining('탐색 중'), findsOneWidget);
    expect(find.textContaining('지나간 순간'), findsNothing);
    expect(find.textContaining('MOMENTS'), findsNothing);
    await tester.tap(find.byKey(const Key('moment-browse-close')));
    await tester.pumpAndSettle();
    expect(find.text('$year년 8월'), findsOneWidget);
    expect(find.byKey(const Key('moment-browse-close')), findsNothing);
    expect(find.textContaining('지나간 순간'), findsWidgets);
    await tester.tap(find.text('$year년 8월'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('전체 기간'));
    await tester.pumpAndSettle();
    expect(repository.months.last, isNull);
  });

  testWidgets('사진이 없으면 찾을 수 없다는 안내를 표시한다', (tester) async {
    await _pump(tester, _Repository()..missing = true);
    expect(find.text('이 순간을 찾을 수 없어요.'), findsOneWidget);
    expect(find.byType(MomentDetailContent), findsNothing);
  });

  testWidgets('로딩 중에도 뒤로가기로 이전 화면에 돌아간다', (tester) async {
    final pending = Completer<MomentPage>();
    final repository = _Repository()..pending = pending;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [momentRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const MomentDetailPage(photoId: 'photo-1'),
                  ),
                ),
                child: const Text('상세 열기'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('상세 열기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(DalmLoadingSkeleton), findsOneWidget);
    await tester.tap(find.byTooltip('뒤로 가기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('상세 열기'), findsOneWidget);
    pending.complete(const MomentPage(items: [], hasNext: false));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  test('목록에서 조회한 항목은 추가 요청 없이 상세에 사용한다', () async {
    final repository = _Repository();
    final container = ProviderContainer(
      overrides: [momentRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    await container.read(
      momentListViewModelProvider(MomentStatus.searching).future,
    );
    container.listen(momentDetailViewModelProvider('photo-1'), (_, _) {});
    final detail = await container.read(
      momentDetailViewModelProvider('photo-1').future,
    );
    expect(detail?.photoId, 'photo-1');
    expect(repository.calls.length, 1);
  });

  test('직접 진입하면 다음 페이지까지 조회해 사진을 찾는다', () async {
    final repository = _Repository()..paginate = true;
    final container = ProviderContainer(
      overrides: [momentRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    container.listen(momentDetailViewModelProvider('photo-1'), (_, _) {});
    final detail = await container.read(
      momentDetailViewModelProvider('photo-1').future,
    );
    expect(detail?.photoId, 'photo-1');
    expect(repository.calls, [
      (MomentStatus.searching, null),
      (MomentStatus.searching, 'next'),
    ]);
  });

  test('반복된 커서 응답으로 조회가 끝없이 이어지지 않는다', () async {
    final repository = _Repository()..badCursor = true;
    final container = ProviderContainer(
      overrides: [momentRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    container.listen(momentDetailViewModelProvider('photo-1'), (_, _) {});
    await expectLater(
      container.read(momentDetailViewModelProvider('photo-1').future),
      throwsFormatException,
    );
    expect(repository.calls.length, 2);
  });
}

Future<void> _pump(
  WidgetTester tester,
  _Repository repository, {
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        momentRepositoryProvider.overrideWithValue(repository),
        momentManagementRepositoryProvider.overrideWithValue(
          _ManagementRepository(),
        ),
      ],
      child: MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const MomentDetailPage(photoId: 'photo-1'),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

final class _Repository implements MomentRepository {
  final months = <String?>[];
  final calls = <(MomentStatus, String?)>[];
  bool fail = false;
  bool expired = false;
  bool missing = false;
  bool paginate = false;
  bool badCursor = false;
  Completer<MomentPage>? pending;

  @override
  Future<MomentPage> getMoments({
    required MomentStatus status,
    String? month,
    String? cursor,
    int size = 20,
  }) async {
    months.add(month);
    calls.add((status, cursor));
    if (pending != null) return pending!.future;
    if (fail) throw Exception('연결 실패');
    if (badCursor || (paginate && cursor == null)) {
      return const MomentPage(items: [], hasNext: true, nextCursor: 'next');
    }
    if (missing ||
        status != (expired ? MomentStatus.expired : MomentStatus.searching)) {
      return const MomentPage(items: [], hasNext: false);
    }
    return MomentPage(
      items: [
        MomentSummary(
          photoId: 'photo-1',
          imageUrl: 'https://example.com/photo.jpg',
          aiTitle: '비가 그친 골목의 빛',
          status: expired ? MomentStatus.expired : MomentStatus.searching,
          registeredAt: DateTime(2026, 8, 3, 21, 17),
          remainingDays: expired ? null : 4,
          searchExpiresAt: DateTime(2026, 8, 10, 21, 17),
        ),
      ],
      hasNext: false,
    );
  }
}

final class _ManagementRepository implements MomentManagementRepository {
  @override
  Future<SearchNotificationSettings> getSearchNotifications() async =>
      const SearchNotificationSettings(
        matchEnabled: true,
        searchExpiredEnabled: true,
      );
  @override
  Future<SearchNotificationSettings> setSearchNotifications(
    bool enabled,
  ) async => SearchNotificationSettings(
    matchEnabled: enabled,
    searchExpiredEnabled: enabled,
  );
  @override
  Future<SearchNotificationSettings> setNotificationSetting(
    NotificationSetting setting,
    bool enabled,
  ) async => throw UnimplementedError();
  @override
  Future<void> deletePhoto(String photoId) async =>
      throw StateError('이 테스트에서는 삭제하지 않습니다.');
  @override
  Future<bool> canRegisterToday() async => false;
}

final class _PaginatedRepository implements MomentRepository {
  @override
  Future<MomentPage> getMoments({
    required MomentStatus status,
    String? month,
    String? cursor,
    int size = 20,
  }) async {
    if (status != MomentStatus.searching) {
      return const MomentPage(items: [], hasNext: false);
    }
    final first = MomentSummary(
      photoId: 'first',
      imageUrl: 'https://example.com/first.jpg',
      status: status,
      registeredAt: DateTime(2026, 8, 3),
      aiTitle: '첫 번째 사진',
      remainingDays: 4,
    );
    if (cursor == null) {
      return MomentPage(items: [first], hasNext: true, nextCursor: 'next');
    }
    return MomentPage(
      items: [
        first,
        MomentSummary(
          photoId: 'second',
          imageUrl: 'https://example.com/second.jpg',
          status: status,
          registeredAt: DateTime(2026, 8, 2),
          aiTitle: '두 번째 사진',
          remainingDays: 4,
        ),
      ],
      hasNext: false,
    );
  }
}
