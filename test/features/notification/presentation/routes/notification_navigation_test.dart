import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/features/notification/presentation/routes/notification_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  test('알림으로 연 상세 화면은 관련 탭으로 돌아간다', () {
    expect(notificationBackLocation('/postcards/p-1'), AppRoutes.postcards);
    expect(
      notificationBackLocation('/postcards/p-1?closed=true'),
      AppRoutes.postcards,
    );
    expect(notificationBackLocation('/matches/m-1'), AppRoutes.moments);
    expect(notificationBackLocation(AppRoutes.notifications), AppRoutes.home);
  });

  test('탭 화면과 진입 화면은 돌아갈 곳을 따로 두지 않는다', () {
    for (final location in [
      AppRoutes.home,
      AppRoutes.moments,
      AppRoutes.postcards,
      AppRoutes.login,
      AppRoutes.onboarding,
    ]) {
      expect(notificationBackLocation(location), isNull, reason: location);
    }
  });

  group('openNotificationLocation', () {
    late GoRouter router;

    Widget page(String name) => Scaffold(body: Text(name));

    setUp(() {
      router = GoRouter(
        initialLocation: AppRoutes.splash,
        routes: [
          GoRoute(path: AppRoutes.splash, builder: (_, _) => page('splash')),
          // 앱처럼 탭 화면은 바텀 네비게이션 셸 안에, 상세 화면은 셸 밖에 둔다.
          StatefulShellRoute.indexedStack(
            builder: (_, _, shell) => shell,
            branches: [
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: AppRoutes.home,
                    builder: (_, _) => page('home'),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: AppRoutes.postcards,
                    builder: (_, _) => page('postcards'),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/postcards/:postcardId',
            builder: (_, state) =>
                page('postcard ${state.pathParameters['postcardId']}'),
          ),
        ],
      );
    });

    tearDown(() => router.dispose());

    testWidgets('상세 화면 아래에 관련 탭을 남겨 뒤로 갈 수 있다', (tester) async {
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));

      openNotificationLocation(router, '/postcards/p-1');
      await tester.pumpAndSettle();

      expect(find.text('postcard p-1'), findsOneWidget);
      expect(router.canPop(), isTrue);

      router.pop();
      await tester.pumpAndSettle();

      expect(find.text('postcards'), findsOneWidget);
      expect(router.state.uri.path, AppRoutes.postcards);
    });

    testWidgets('앱을 쓰던 중에 알림을 눌러도 상세 화면에서 관련 탭으로 돌아간다', (tester) async {
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      router.go(AppRoutes.home);
      await tester.pumpAndSettle();

      openNotificationLocation(router, '/postcards/p-2');
      await tester.pumpAndSettle();
      expect(find.text('postcard p-2'), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.postcards);
    });

    testWidgets('열려 있던 창은 닫고 옮겨서 돌아왔을 때 남지 않는다', (tester) async {
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      router.go(AppRoutes.home);
      await tester.pumpAndSettle();
      showModalBottomSheet<void>(
        context: router.routerDelegate.navigatorKey.currentContext!,
        builder: (_) => const Text('사진 고르기'),
      );
      await tester.pumpAndSettle();
      expect(find.text('사진 고르기'), findsOneWidget);

      openNotificationLocation(router, '/postcards/p-3');
      await tester.pumpAndSettle();
      expect(find.text('postcard p-3'), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('사진 고르기'), findsNothing);
      expect(find.text('postcards'), findsOneWidget);
    });

    testWidgets('탭 화면은 그대로 이동한다', (tester) async {
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));

      openNotificationLocation(router, AppRoutes.home);
      await tester.pumpAndSettle();

      expect(find.text('home'), findsOneWidget);
      expect(router.canPop(), isFalse);
    });
  });
}
