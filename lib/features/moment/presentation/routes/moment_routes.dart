import 'package:dalm/app/router/app_placeholder_page.dart';
import 'package:dalm/app/router/app_routes.dart';
import 'package:go_router/go_router.dart';

import '../pages/moment_page.dart';
import '../../../match/presentation/routes/match_routes.dart';

abstract final class MomentRouteLocations {
  static const detailPattern = '${AppRoutes.moments}/:momentId';

  static String detail(String momentId) {
    return '${AppRoutes.moments}/$momentId';
  }
}

/// 바텀 내비게이션이 표시되는 순간들 메인 화면
final momentShellRoutes = <RouteBase>[
  GoRoute(
    path: AppRoutes.moments,
    builder: (context, state) {
      return MomentPage(
        onRecordPressed: () {
          // TODO: 나의 기록 화면으로 이동
        },
        onMatchedMomentTap: (matchId) {
          context.push(MatchRouteLocations.detail(matchId));
        },
        onSearchingMomentTap: (photoId) {
          context.push(MomentRouteLocations.detail(photoId));
        },
      );
    },
  ),
];

/// 바텀 내비게이션 없이 표시되는 순간 상세 화면
final momentRootRoutes = <RouteBase>[
  GoRoute(
    path: MomentRouteLocations.detailPattern,
    builder: (context, state) {
      final momentId = state.pathParameters['momentId']!;

      return AppPlaceholderPage(title: '순간 상세: $momentId');
    },
  ),
];
