import '../entities/app_notification.dart';
import '../entities/notification_page.dart';

abstract interface class NotificationRepository {
  Future<NotificationPage> getNotifications({
    bool unreadOnly = false,
    int size = 20,
    String? cursor,
  });

  Future<AppNotification> markAsRead(String notificationId);

  Future<void> markAllAsRead();

  Future<void> deleteNotification(String notificationId);
}
