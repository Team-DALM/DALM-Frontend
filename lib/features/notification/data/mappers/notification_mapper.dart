import '../../domain/entities/app_notification.dart';
import '../../domain/entities/notification_page.dart';
import '../dtos/notification_dto.dart';
import '../dtos/notification_list_dto.dart';

abstract final class NotificationMapper {
  static AppNotification toEntity(NotificationDto dto) {
    return AppNotification(
      id: dto.id,
      type: dto.type,
      title: dto.title,
      message: dto.message,
      targetType: dto.targetType,
      targetId: dto.targetId,
      isRead: dto.isRead,
      createdAt: dto.createdAt,
    );
  }

  static NotificationPage toPage(NotificationListDto dto) {
    return NotificationPage(
      items: List.unmodifiable(dto.items.map(toEntity)),
      unreadCount: dto.unreadCount,
      nextCursor: dto.nextCursor,
      hasNext: dto.hasNext,
    );
  }
}
