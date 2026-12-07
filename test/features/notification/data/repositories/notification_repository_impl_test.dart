import 'package:dalm/features/notification/data/datasources/notification_remote_data_source.dart';
import 'package:dalm/features/notification/data/dtos/notification_dto.dart';
import 'package:dalm/features/notification/data/dtos/notification_list_dto.dart';
import 'package:dalm/features/notification/data/repositories/notification_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('DataSource의 알림 DTO를 Entity로 변환한다', () async {
    final dataSource = _FakeNotificationRemoteDataSource();
    final repository = NotificationRepositoryImpl(dataSource);

    final page = await repository.getNotifications(
      unreadOnly: true,
      size: 10,
      cursor: 'next-cursor',
    );
    final read = await repository.markAsRead('notification-id');
    await repository.markAllAsRead();

    expect(dataSource.receivedUnreadOnly, isTrue);
    expect(dataSource.receivedSize, 10);
    expect(dataSource.receivedCursor, 'next-cursor');
    expect(page.items.single.id, 'notification-id');
    expect(page.unreadCount, 1);
    expect(read.isRead, isTrue);
    expect(dataSource.markAllCalled, isTrue);
  });
}

final class _FakeNotificationRemoteDataSource
    implements NotificationRemoteDataSource {
  bool? receivedUnreadOnly;
  int? receivedSize;
  String? receivedCursor;
  bool markAllCalled = false;

  @override
  Future<NotificationListDto> getNotifications({
    bool unreadOnly = false,
    int size = 20,
    String? cursor,
  }) async {
    receivedUnreadOnly = unreadOnly;
    receivedSize = size;
    receivedCursor = cursor;

    return NotificationListDto(
      items: [_notificationDto(isRead: false)],
      unreadCount: 1,
      nextCursor: null,
      hasNext: false,
    );
  }

  @override
  Future<NotificationDto> markAsRead(String notificationId) async {
    expect(notificationId, 'notification-id');
    return _notificationDto(isRead: true);
  }

  @override
  Future<void> deleteNotification(String notificationId) async {}

  @override
  Future<void> markAllAsRead() async {
    markAllCalled = true;
  }
}

NotificationDto _notificationDto({required bool isRead}) {
  return NotificationDto(
    id: 'notification-id',
    type: 'POSTCARD_RECEIVED',
    title: '새 엽서가 도착했어요',
    message: '당신의 순간에 따뜻한 답장이 도착했어요.',
    targetType: 'POSTCARD',
    targetId: 'postcard-id',
    isRead: isRead,
    createdAt: DateTime.utc(2026, 12, 5, 12),
  );
}
