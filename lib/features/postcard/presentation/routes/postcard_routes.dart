import 'package:dalm/app/router/app_routes.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../match/presentation/routes/match_routes.dart';
import '../pages/postcard_archive_page.dart';
import '../pages/postcard_detail_page.dart';
import '../pages/postcard_open_page.dart';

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
  GoRoute(
    path: PostcardRouteLocations.threadPattern,
    builder: _buildConversation,
  ),
  GoRoute(
    path: PostcardRouteLocations.detailPattern,
    builder: (context, state) {
      if (state.uri.queryParameters['closed'] == 'true') {
        return _buildConversation(context, state);
      }
      final fromThread = state.uri.queryParameters['from'] == 'thread';
      return PostcardOpenPage(
        postcardId: state.pathParameters['postcardId']!,
        onWrite: (id) => _write(context, id),
        // 답장까지 마쳤으니 엽서를 열기 전 화면(엽서함이나 대화)으로 돌아간다.
        onReplied: () =>
            context.canPop() ? context.pop() : context.go(AppRoutes.postcards),
        onOpenThread: fromThread
            ? null
            : (matchId) => context.push(PostcardRouteLocations.thread(matchId)),
        onBlocked: () => context.go(AppRoutes.postcards),
      );
    },
  ),
];

Widget _buildConversation(BuildContext context, GoRouterState state) =>
    PostcardDetailPage(
      matchId: state.pathParameters['matchId'],
      postcardId: state.pathParameters['postcardId'],
      onOpenPostcard: (id) =>
          context.push('${PostcardRouteLocations.detail(id)}?from=thread'),
      onWrite: (id) => _write(context, id),
      onOpenMatch: (id) => context.push(MatchRouteLocations.detail(id)),
      // 엽서함 목록은 탭으로 돌아오면 refreshRouteData가 다시 받는다.
      onBlocked: () => context.go(AppRoutes.postcards),
    );

Future<void> _write(BuildContext context, String matchId) =>
    context.push<void>(MatchRouteLocations.postcardWrite(matchId));
