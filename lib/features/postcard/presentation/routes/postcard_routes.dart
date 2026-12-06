import 'package:dalm/app/router/app_routes.dart';
import 'package:go_router/go_router.dart';

import '../../../match/presentation/routes/match_routes.dart';
import '../../domain/postcard_repository.dart';
import '../pages/postcard_archive_page.dart';
import '../pages/postcard_detail_page.dart';

abstract final class PostcardRouteLocations {
  static const detailPattern = '${AppRoutes.postcards}/:postcardId';

  static String detail(String postcardId, {PostcardFolder? folder}) => Uri(
    pathSegments: ['', 'postcards', postcardId],
    queryParameters: folder == null ? null : {'folder': folder.name},
  ).toString();
}

final postcardShellRoutes = <RouteBase>[
  GoRoute(
    path: AppRoutes.postcards,
    builder: (context, state) => PostcardArchivePage(
      onOpen: (id, folder) =>
          context.push(PostcardRouteLocations.detail(id, folder: folder)),
    ),
  ),
];

final postcardRootRoutes = <RouteBase>[
  GoRoute(
    path: PostcardRouteLocations.detailPattern,
    builder: (context, state) {
      final folder = switch (state.uri.queryParameters['folder']) {
        'received' => PostcardFolder.received,
        'sent' => PostcardFolder.sent,
        _ => null,
      };
      return PostcardDetailPage(
        postcardKey: (id: state.pathParameters['postcardId']!, folder: folder),
        onOpenMatch: (id) => context.push(MatchRouteLocations.detail(id)),
      );
    },
  ),
];
