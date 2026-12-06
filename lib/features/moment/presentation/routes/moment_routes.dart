import 'package:dalm/app/router/app_routes.dart';
import 'package:go_router/go_router.dart';

import '../pages/moment_page.dart';
import '../pages/moment_record_page.dart';
import '../pages/moment_detail_page.dart';
import '../pages/moment_deleted_page.dart';
import '../../domain/entities/moment_management.dart';
import '../../../match/presentation/routes/match_routes.dart';

abstract final class MomentRouteLocations {
  static const record = '${AppRoutes.moments}/record';
  static const detailPattern = '${AppRoutes.moments}/:momentId';

  static const deletedPattern = '${AppRoutes.moments}/:momentId/deleted';

  static String deleted(String momentId) => '${detail(momentId)}/deleted';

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
        onRecordPressed: () => context.push(MomentRouteLocations.record),
        onMatchedMomentTap: (matchId) {
          context.push(MatchRouteLocations.detail(matchId));
        },
        onExpiredMomentTap: (photoId) {
          context.push(MomentRouteLocations.detail(photoId));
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
    path: MomentRouteLocations.record,
    builder: (context, state) => MomentRecordPage(
      onBack: () {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRoutes.moments);
        }
      },
      onOpen: (moment) => context.push(
        moment.matchId == null
            ? MomentRouteLocations.detail(moment.photoId)
            : MatchRouteLocations.detail(moment.matchId!),
      ),
    ),
  ),
  GoRoute(
    path: MomentRouteLocations.deletedPattern,
    builder: (context, state) {
      final extra = state.extra;
      return MomentDeletedPage(
        result: extra is MomentDeletionResult
            ? extra
            : const MomentDeletionResult(wasTodayPhoto: false),
        onReturnToMoments: () => context.go(AppRoutes.moments),
        onNavigationTap: (index) => context.go(
          [
            AppRoutes.home,
            AppRoutes.moments,
            AppRoutes.postcards,
            AppRoutes.profile,
          ][index],
        ),
      );
    },
  ),
  GoRoute(
    path: MomentRouteLocations.detailPattern,
    builder: (context, state) {
      final momentId = state.pathParameters['momentId']!;

      return MomentDetailPage(
        photoId: momentId,
        onDeleted: (result) => context.replace(
          MomentRouteLocations.deleted(momentId),
          extra: result,
        ),
      );
    },
  ),
];
