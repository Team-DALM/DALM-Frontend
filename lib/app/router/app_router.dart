import 'dart:async';

import 'package:dalm/features/auth/presentation/routes/auth_routes.dart';
import 'package:dalm/features/home/presentation/routes/home_routes.dart';
import 'package:dalm/features/match/presentation/routes/match_routes.dart';
import 'package:dalm/features/moment/presentation/routes/moment_routes.dart';
import 'package:dalm/features/notification/presentation/routes/notification_routes.dart';
import 'package:dalm/features/photo/presentation/routes/photo_routes.dart';
import 'package:dalm/features/postcard/presentation/routes/postcard_routes.dart';
import 'package:dalm/features/profile/presentation/routes/profile_routes.dart';
import 'package:dalm/features/safety/presentation/routes/safety_routes.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'app_routes.dart';
import 'dalm_fade_page.dart';
import 'dalm_navigation_shell.dart';
import 'route_data_refresh.dart';

final appInitialLocationProvider = Provider<String>((ref) => AppRoutes.splash);

final appRouterProvider = Provider<GoRouter>((ref) {
  // 탭 위로 덮어 여는 하위 화면(예: 사진 올리는 중)을 위한 최상위 navigator.
  final rootNavigatorKey = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: ref.read(appInitialLocationProvider),
    routes: [
      // 바텀 네비게이션 없이 열리는 화면
      ...authRootRoutes,
      ...momentRootRoutes,
      ...notificationRootRoutes,
      ...postcardRootRoutes,
      ...profileRootRoutes,
      ...photoRootRoutes,
      ...matchRootRoutes,
      ...safetyRootRoutes,

      // 바텀 네비게이션이 있는 화면
      StatefulShellRoute(
        navigatorContainerBuilder: (context, shell, children) =>
            DalmTabTransition(index: shell.currentIndex, children: children),
        // 시작 화면이나 로그인 다음에 오므로 서서히 나타난다.
        pageBuilder: (context, state, navigationShell) {
          return DalmFadePage(
            key: state.pageKey,
            child: DalmNavigationShell(navigationShell: navigationShell),
          );
        },
        branches: [
          StatefulShellBranch(
            routes: homeShellRoutes(rootNavigatorKey: rootNavigatorKey),
          ),
          StatefulShellBranch(routes: momentShellRoutes),
          StatefulShellBranch(routes: postcardShellRoutes),
          StatefulShellBranch(routes: profileShellRoutes),
        ],
      ),
    ],
  );

  final delegate = router.routerDelegate;
  Uri? visibleLocation;

  void refreshVisibleRoute({bool resumed = false}) {
    if (delegate.currentConfiguration.isEmpty) return;
    final route = delegate.state;
    final previousLocation = visibleLocation;
    visibleLocation = route.uri;
    if (!resumed &&
        (previousLocation == null || previousLocation == route.uri)) {
      return;
    }
    // 시작 화면은 홈을 방금 미리 불러 두었으므로 버리고 다시 받지 않는다.
    if (!resumed && previousLocation?.path == AppRoutes.splash) return;

    scheduleMicrotask(() {
      if (!ref.mounted || visibleLocation != route.uri) return;
      refreshRouteData(ref, route, resumed: resumed);
    });
  }

  void onRouteChanged() => refreshVisibleRoute();
  delegate.addListener(onRouteChanged);
  final lifecycle = AppLifecycleListener(
    onResume: () => refreshVisibleRoute(resumed: true),
  );
  ref.onDispose(() {
    delegate.removeListener(onRouteChanged);
    lifecycle.dispose();
    router.dispose();
  });

  return router;
});
