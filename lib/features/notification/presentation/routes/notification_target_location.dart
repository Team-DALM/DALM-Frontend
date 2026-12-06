import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/features/match/presentation/routes/match_routes.dart';
import 'package:dalm/features/notification/domain/entities/app_notification.dart';
import 'package:dalm/features/postcard/presentation/routes/postcard_routes.dart';

String? notificationTargetLocation(AppNotification notification) =>
    notificationDataTargetLocation(
      type: notification.type,
      targetId: notification.targetId,
      systemToNotificationList: false,
    );

String? notificationDataTargetLocation({
  required String type,
  required String? targetId,
  bool systemToNotificationList = true,
}) {
  return switch (type.toUpperCase()) {
    'VALIDATION_PASSED' || 'PHOTO_REJECTED' || 'SEARCH_EXPIRED' =>
      AppRoutes.home,
    'MATCHED' when targetId != null && targetId.isNotEmpty =>
      MatchRouteLocations.detail(targetId),
    'POSTCARD_RECEIVED' when targetId != null && targetId.isNotEmpty =>
      PostcardRouteLocations.detail(targetId),
    'SYSTEM' when systemToNotificationList => AppRoutes.notifications,
    _ => null,
  };
}
