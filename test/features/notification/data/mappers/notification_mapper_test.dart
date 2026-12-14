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
    expect(notification.myImageUrl, isNull);
    expect(notification.partnerImageUrl, isNull);
  });

  test('알림에 붙은 두 장면 사진 주소를 읽고, 빈 값은 사진 없음으로 둔다', () {
    final dto = NotificationListDto.fromJson({
      'items': [
        {
          'id': 'matched',
          'type': 'MATCHED',
          'title': '닮은 순간을 발견했어요',
          'message': '매칭을 확인해보세요.',
          'target_type': 'MATCH',
          'target_id': 'match-id',
          'is_read': false,
          'created_at': '2026-12-05T12:00:00Z',
          'my_image_url': '/images/my.jpg',
          'partner_image_url': '/images/partner.jpg',
        },
        {
          'id': 'system',
          'type': 'SYSTEM',
          'title': '신고 검토가 완료됐어요',
          'message': '처리 결과를 확인해 보세요.',
          'target_type': null,
          'target_id': null,
          'is_read': true,
          'created_at': '2026-12-05T12:00:00Z',
          'my_image_url': '  ',
        },
      ],
      'unread_count': 1,
      'next_cursor': null,
      'has_next': false,
    });

    final items = NotificationMapper.toPage(dto).items;

    expect(items[0].myImageUrl, '/images/my.jpg');
    expect(items[0].partnerImageUrl, '/images/partner.jpg');
    expect(items[1].myImageUrl, isNull);
    expect(items[1].partnerImageUrl, isNull);
  });
}
