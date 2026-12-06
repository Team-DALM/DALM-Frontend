import 'app_notification.dart';

final class NotificationPage {
  const NotificationPage({
    required this.items,
    required this.unreadCount,
    required this.nextCursor,
    required this.hasNext,
  });

  final List<AppNotification> items;
  final int unreadCount;
  final String? nextCursor;
  final bool hasNext;
}
