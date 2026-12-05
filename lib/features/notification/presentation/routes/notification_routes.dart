import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/features/notification/presentation/views/notification_screen.dart';
import 'package:go_router/go_router.dart';

final notificationRootRoutes = <RouteBase>[
  GoRoute(
    path: AppRoutes.notifications,
    builder: (context, state) => const NotificationScreen(),
  ),
];
