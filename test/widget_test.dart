import 'package:dalm/app/router/dalm_navigation_shell.dart';
import 'package:dalm/app/router/app_router.dart';
import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/features/home/data/providers/home_data_providers.dart';
import 'package:dalm/features/home/domain/entities/home_overview.dart';
import 'package:dalm/features/home/domain/repositories/home_repository.dart';
import 'package:dalm/features/notification/presentation/providers/unread_notification_count_provider.dart';
import 'package:dalm/app/app.dart';
import 'package:dalm/app/theme/dalm_theme.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/core/widgets/dalm_button.dart';
import 'package:dalm/core/widgets/dalm_bottom_navigation_bar.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('탭을 연달아 선택해도 이동 중인 화면 위치가 뛰지 않는다', (tester) async {
    Widget host(int index) => MaterialApp(
      home: DalmTabTransition(
        index: index,
        children: [
          for (var i = 0; i < 3; i++) SizedBox.expand(key: ValueKey('page-$i')),
        ],
      ),
    );
    await tester.pumpWidget(host(0));
    await tester.pumpWidget(host(1));
    await tester.pump(const Duration(milliseconds: 120));
    final middle = find.byKey(const ValueKey('page-1'));
    final position = tester.getTopLeft(middle);
    expect(position.dx, greaterThan(0));
    await tester.pumpWidget(host(2));
    expect(tester.getTopLeft(middle), position);
    await tester.pumpAndSettle();
    expect(middle, findsNothing);
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('page-2'))),
      Offset.zero,
    );
  });

  testWidgets('탭 전환 중 이전 화면을 유지하고 입력은 새 탭으로 전달한다', (tester) async {
    var previousTaps = 0;
    var nextTaps = 0;
    final children = [
      Center(
        child: TextButton(
          onPressed: () => previousTaps++,
          child: const Text('이전 탭'),
        ),
      ),
      Center(
        child: TextButton(
          onPressed: () => nextTaps++,
          child: const Text('새 탭'),
        ),
      ),
    ];
    Widget host(int index) => MaterialApp(
      home: Scaffold(
        body: DalmTabTransition(index: index, children: children),
      ),
    );

    await tester.pumpWidget(host(0));
    final previousElement = tester.element(find.text('이전 탭'));
    await tester.pumpWidget(host(1));
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text('이전 탭'), findsOneWidget);
    await tester.tap(find.text('새 탭'));
    expect(nextTaps, 1);
    expect(previousTaps, 0);
    await tester.pumpAndSettle();
    expect(find.text('이전 탭'), findsNothing);
    expect(
      tester.element(find.text('이전 탭', skipOffstage: false)),
      same(previousElement),
    );
  });

  testWidgets('DALM 앱이 스플래시 화면으로 시작된다', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: DalmApp()));

    expect(find.text('서로 다른 하루가\n잠시 서로를 닮았어요.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('홈 복귀와 앱 재개 시 당겨서 새로고침하지 않아도 다시 조회한다', (tester) async {
    final repository = _HomeRepository();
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
    expect(repository.requests, 1);

    final router = container.read(appRouterProvider);
    router.push<void>(AppRoutes.matching);
    await tester.pumpAndSettle();
    expect(repository.requests, 1);
    router.pop();
    await tester.pumpAndSettle();
    expect(repository.requests, 2);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(repository.requests, 3);
  });

  testWidgets('공통 버튼과 탭은 리플 없이 탭 동작을 처리한다', (tester) async {
    var taps = 0;
    void onTap() => taps++;

    await tester.pumpWidget(
      MaterialApp(
        theme: DalmTheme.light,
        home: DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: DalmAppBar(
              title: '알림',
              showBackButton: true,
              onBackPressed: onTap,
              actionLabel: '모두 읽음',
              onActionPressed: onTap,
            ),
            body: Column(
              children: [
                const TabBar(
                  tabs: [
                    Tab(text: '탐색 중'),
                    Tab(text: '발견'),
                  ],
                ),
                DalmButton(label: '완료', onPressed: onTap),
              ],
            ),
            bottomNavigationBar: DalmBottomNavigationBar(
              currentIndex: 0,
              onTap: (_) => onTap(),
            ),
          ),
        ),
      ),
    );

    final tab = find.text('발견');
    for (final target in [
      find.byIcon(CupertinoIcons.chevron_back),
      find.text('모두 읽음'),
      find.text('완료'),
      // 하단 바에는 글자가 없어 아이콘 그림으로 찾는다.
      find.byWidgetPredicate(
        (widget) =>
            widget is SvgPicture &&
            widget.bytesLoader.toString().contains('nav_postcards'),
      ),
      tab,
    ]) {
      final inkFinder = find
          .ancestor(of: target, matching: find.byType(InkWell))
          .first;
      final ink = tester.widget<InkWell>(inkFinder);
      expect(
        ink.splashFactory ?? Theme.of(tester.element(inkFinder)).splashFactory,
        same(NoSplash.splashFactory),
      );
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    expect(taps, 4);
    expect(DefaultTabController.of(tester.element(tab)).index, 1);
  });

  testWidgets('바텀 네비게이션 메뉴를 표시한다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: DalmBottomNavigationBar(
            currentIndex: 0,
            onTap: _onNavigationTap,
          ),
        ),
      ),
    );

    // 이름은 글자로 보이지 않고 화면 낭독용으로만 남는다.
    for (final label in ['오늘', '순간들', '엽서함', '나']) {
      expect(find.text(label), findsNothing);
      expect(find.bySemanticsLabel(label), findsOneWidget);
    }
  });
}

void _onNavigationTap(int index) {}

class _HomeRepository implements HomeRepository {
  int requests = 0;

  @override
  Future<HomeOverview> getHomeOverview() async {
    requests++;
    return const HomeOverview(
      canRegister: true,
      todayPhoto: null,
      searchingMoments: [],
      recentMatch: null,
      unviewedMatchCount: 0,
    );
  }
}
