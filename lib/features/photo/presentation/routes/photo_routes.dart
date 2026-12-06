import 'dart:typed_data';

import 'package:dalm/app/router/app_routes.dart';
import 'package:go_router/go_router.dart';

import '../pages/photo_selection_page.dart';

final photoRootRoutes = <RouteBase>[
  GoRoute(
    path: AppRoutes.photoUpload,
    builder: (context, state) {
      final photo = state.extra;
      return PhotoSelectionPage(
        initialPhoto: photo is Uint8List ? photo : null,
      );
    },
  ),
];
