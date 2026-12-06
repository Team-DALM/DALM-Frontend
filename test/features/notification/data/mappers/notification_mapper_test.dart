import 'package:dalm/features/notification/data/dtos/notification_list_dto.dart';
import 'package:dalm/features/notification/data/mappers/notification_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('알림 목록 JSON을 파싱하고 Entity로 변환한다', () {
    final dto = NotificationListDto.fromJson({
      'items': [
        {
          'id': '3fa85f64-5717-4562-b3fc-2c963f66afa6',
          'type': 'POSTCARD_RECEIVED',
          'title': '새 엽서가 도착했어요',
          'message': '당신의 순간에 따뜻한 답장이 도착했어요.',
          'target_type': null,
          'target_id': null,
          'is_read': false,
          'created_at': '2026-12-05T12:00:00Z',
        },
      ],
      'unread_count': 1,
      'next_cursor': 'next-cursor',
      'has_next': true,
    });

    final page = NotificationMapper.toPage(dto);
    final notification = page.items.single;

    expect(notification.id, '3fa85f64-5717-4562-b3fc-2c963f66afa6');
    expect(notification.targetType, isNull);
    expect(notification.targetId, isNull);
    expect(notification.isRead, isFalse);
    expect(notification.createdAt, DateTime.utc(2026, 12, 5, 12));
    expect(page.unreadCount, 1);
    expect(page.nextCursor, 'next-cursor');
    expect(page.hasNext, isTrue);
  });
}
