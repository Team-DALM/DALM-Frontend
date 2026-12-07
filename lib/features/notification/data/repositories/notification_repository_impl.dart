import '../../domain/entities/app_notification.dart';
import '../../domain/entities/notification_page.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_remote_data_source.dart';
import '../mappers/notification_mapper.dart';

final class NotificationRepositoryImpl implements NotificationRepository {
  const NotificationRepositoryImpl(this._remoteDataSource);

  final NotificationRemoteDataSource _remoteDataSource;

  @override
  Future<NotificationPage> getNotifications({
    bool unreadOnly = false,
    int size = 20,
    String? cursor,
  }) async {
    final dto = await _remoteDataSource.getNotifications(
      unreadOnly: unreadOnly,
      size: size,
      cursor: cursor,
    );

    return NotificationMapper.toPage(dto);
  }

  @override
  Future<AppNotification> markAsRead(String notificationId) async {
    final dto = await _remoteDataSource.markAsRead(notificationId);

    return NotificationMapper.toEntity(dto);
  }

  @override
  Future<void> markAllAsRead() {
    return _remoteDataSource.markAllAsRead();
  }

  @override
  Future<void> deleteNotification(String notificationId) =>
      _remoteDataSource.deleteNotification(notificationId);
}
