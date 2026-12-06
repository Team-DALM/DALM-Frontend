import 'package:dalm/app/router/app_placeholder_page.dart';
import 'package:dalm/app/router/app_routes.dart';
import 'package:go_router/go_router.dart';

import '../../../moment/presentation/routes/moment_routes.dart';
import '../pages/match_detail_page.dart';
import '../pages/match_reveal_page.dart';

abstract final class MatchRouteLocations {
  static const _matches = '/matches';
  static const detailPattern = '$_matches/:matchId';

  static String detail(String matchId) =>
      '$_matches/${Uri.encodeComponent(matchId)}';

  static String reveal(String matchId) => Uri(
    path: AppRoutes.matching,
    queryParameters: {'matchId': matchId},
  ).toString();

  static String similarity(String matchId) => '${detail(matchId)}/similarity';

  static String postcardWrite(String matchId) {
    return '${detail(matchId)}/postcard/write';
  }

  static String evaluation(String matchId) => '${detail(matchId)}/evaluation';

  static String report(String matchId) => '${detail(matchId)}/report';
}

final matchRootRoutes = <RouteBase>[
  GoRoute(
    path: AppRoutes.matching,
    builder: (context, state) {
      final id = state.uri.queryParameters['matchId'];
      if (id == null || id.isEmpty) {
        return const AppPlaceholderPage(title: '매칭을 찾지 못했어요.');
      }
      return MatchRevealPage(
        matchId: id,
        onOpen: () => context.replace(MatchRouteLocations.detail(id)),
      );
    },
  ),
  GoRoute(
    path: MatchRouteLocations.detailPattern,
    builder: (context, state) {
      final matchId = state.pathParameters['matchId']!;

      return MatchDetailPage(
        matchId: matchId,
        onSearchingDetail: (photoId) =>
            context.push(MomentRouteLocations.detail(photoId)),
        onPostcardWrite: () =>
            context.push(MatchRouteLocations.postcardWrite(matchId)),
      );
    },
    routes: [
      GoRoute(
        path: 'similarity',
        builder: (context, state) {
          final id = state.pathParameters['matchId']!;
          return MatchDetailPage(
            matchId: id,
            onSearchingDetail: (photoId) =>
                context.push(MomentRouteLocations.detail(photoId)),
            onPostcardWrite: () =>
                context.push(MatchRouteLocations.postcardWrite(id)),
          );
        },
      ),
      GoRoute(
        path: 'postcard/write',
        builder: (context, state) {
          return const AppPlaceholderPage(title: '익명 엽서 쓰기');
        },
      ),
      GoRoute(
        path: 'evaluation',
        builder: (context, state) {
          return const AppPlaceholderPage(title: '매칭 평가');
        },
      ),
      GoRoute(
        path: 'report',
        builder: (context, state) {
          return const AppPlaceholderPage(title: '사진 신고');
        },
      ),
    ],
  ),
];
