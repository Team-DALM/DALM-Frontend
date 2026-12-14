import 'package:flutter/widgets.dart';
import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/app/router/dalm_fade_page.dart';
import 'package:go_router/go_router.dart';

import '../pages/moment_page.dart';
import '../pages/moment_detail_page.dart';
import '../pages/moment_deleted_page.dart';
import '../../domain/entities/moment_management.dart';
import '../../domain/entities/moment_status.dart';
import '../../../match/presentation/routes/match_routes.dart';

abstract final class MomentRouteLocations {
  static const browsePattern = '${AppRoutes.moments}/all/:status';
  static String browse(MomentStatus status) =>
      '${AppRoutes.moments}/all/${status.name}';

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
    builder: (context, state) => _moments(context),
    routes: [
      GoRoute(
        path: 'all/:status',
        // 머리말이 같은 자리에 있는 화면이라 밀지 않고 제자리에서 바꾼다.
        pageBuilder: (context, state) => DalmFadePage(
          key: state.pageKey,
          duration: const Duration(milliseconds: 260),
          child: _moments(
            context,
            initialTab:
                momentTabs
                    .where((s) => s.name == state.pathParameters['status'])
                    .firstOrNull ??
                MomentStatus.searching,
          ),
        ),
      ),
    ],
  ),
];

MomentPage _moments(BuildContext context, {MomentStatus? initialTab}) =>
    MomentPage(
      initialTab: initialTab,
      onBrowse: (status) => context.push(MomentRouteLocations.browse(status)),
      onMatchedMomentTap: (id) => context.push(MatchRouteLocations.detail(id)),
      onExpiredMomentTap: (id) => context.push(MomentRouteLocations.detail(id)),
      onSearchingMomentTap: (id) =>
          context.push(MomentRouteLocations.detail(id)),
    );

/// 바텀 내비게이션 없이 표시되는 순간 상세 화면
final momentRootRoutes = <RouteBase>[
  GoRoute(
    path: MomentRouteLocations.deletedPattern,
    builder: (context, state) {
      final extra = state.extra;
      return MomentDeletedPage(
        result: extra is MomentDeletionResult
            ? extra
            : const MomentDeletionResult(wasTodayPhoto: false),
        onReturnToMoments: () => context.go(AppRoutes.moments),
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
