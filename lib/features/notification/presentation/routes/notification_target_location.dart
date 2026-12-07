import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/features/match/presentation/routes/match_routes.dart';
import 'package:dalm/features/notification/domain/entities/app_notification.dart';
import 'package:dalm/features/postcard/presentation/routes/postcard_routes.dart';

String? notificationTargetLocation(AppNotification notification) =>
    notificationDataTargetLocation(
      type: notification.type,
      targetType: notification.targetType,
      targetId: notification.targetId,
      systemToNotificationList: false,
    );

String? notificationDataTargetLocation({
  required String type,
  required String? targetId,
  String? targetType,
  bool systemToNotificationList = true,
}) {
  final id = targetId?.trim();
  final hasId = id != null && id.isNotEmpty;
  final event = type.trim().toUpperCase();

  final target = switch (event) {
    'MATCHED' => 'MATCH',
    'POSTCARD_RECEIVED' => 'POSTCARD',
    _ => targetType?.trim().toUpperCase(),
  };

  return switch (event) {
    'VALIDATION_PASSED' => null,
    'PHOTO_REJECTED' || 'SEARCH_EXPIRED' => AppRoutes.home,
    'SYSTEM' => systemToNotificationList ? AppRoutes.notifications : null,
    _ => switch (target) {
      'MATCH' => hasId ? MatchRouteLocations.detail(id) : AppRoutes.moments,
      'POSTCARD' =>
        hasId ? PostcardRouteLocations.detail(id) : AppRoutes.postcards,
      _ => null,
    },
  };
}
