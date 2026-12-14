import 'package:dalm/app/router/app_routes.dart';
import 'package:go_router/go_router.dart';

import '../../../match/presentation/routes/match_routes.dart';
import '../pages/postcard_archive_page.dart';
import '../pages/postcard_detail_page.dart';

abstract final class PostcardRouteLocations {
  static const detailPattern = '${AppRoutes.postcards}/:postcardId';
  static const threadPattern = '${AppRoutes.postcards}/match/:matchId';

  static String detail(String postcardId) =>
      Uri(pathSegments: ['', 'postcards', postcardId]).toString();

  static String thread(String matchId) =>
      Uri(pathSegments: ['', 'postcards', 'match', matchId]).toString();
}

final postcardShellRoutes = <RouteBase>[
  GoRoute(
    path: AppRoutes.postcards,
    builder: (context, state) => PostcardArchivePage(
      onOpenUnread: (id) => context.push(PostcardRouteLocations.detail(id)),
      onBrowseMoments: () => context.go(AppRoutes.moments),
      onOpen: (thread) {
        final matchId = thread.matchId;
        context.push(
          matchId == null
              ? '${PostcardRouteLocations.detail(thread.latest.postcard.id)}?closed=true'
              : PostcardRouteLocations.thread(matchId),
        );
      },
    ),
  ),
];

final postcardRootRoutes = <RouteBase>[
  for (final path in [
    PostcardRouteLocations.threadPattern,
    PostcardRouteLocations.detailPattern,
  ])
    GoRoute(
      path: path,
      builder: (context, state) => PostcardDetailPage(
        matchId: state.pathParameters['matchId'],
        postcardId: state.pathParameters['postcardId'],
        openOnEntry: state.uri.queryParameters['closed'] != 'true',
        onWrite: (id) =>
            context.push<void>(MatchRouteLocations.postcardWrite(id)),
        onOpenMatch: (id) => context.push(MatchRouteLocations.detail(id)),
      ),
    ),
];
