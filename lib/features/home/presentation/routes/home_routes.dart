import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/features/photo/presentation/routes/photo_routes.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../pages/home_page.dart';

/// 홈 탭 경로. [rootNavigatorKey]는 탭 막대 위로 덮어 여는 하위 화면에 쓴다.
List<RouteBase> homeShellRoutes({
  required GlobalKey<NavigatorState> rootNavigatorKey,
}) => [
  GoRoute(
    path: AppRoutes.home,
    builder: (context, state) {
      return const HomePage();
    },
    routes: photoOverHomeRoutes(rootNavigatorKey: rootNavigatorKey),
  ),
];
