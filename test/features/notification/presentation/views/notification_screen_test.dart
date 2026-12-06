import 'package:dalm/features/notification/data/providers/notification_data_providers.dart';
import 'package:dalm/features/notification/domain/entities/app_notification.dart';
import 'package:dalm/features/notification/domain/entities/notification_page.dart';
import 'package:dalm/features/notification/domain/repositories/notification_repository.dart';
import 'package:dalm/features/notification/presentation/views/notification_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('조회된 알림 목록과 읽지 않은 개수를 보여준다', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notificationRepositoryProvider.overrideWithValue(
            _FakeNotificationRepository(),
          ),
        ],
        child: const MaterialApp(home: NotificationScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1개'), findsOneWidget);
    expect(find.text('새 엽서가 도착했어요'), findsOneWidget);
    expect(find.text('방금 전'), findsOneWidget);
  });
}

final class _FakeNotificationRepository implements NotificationRepository {
  @override
  Future<NotificationPage> getNotifications({
    bool unreadOnly = false,
    int size = 20,
    String? cursor,
  }) async {
    return NotificationPage(
      items: [
        AppNotification(
          id: 'notification-id',
          type: 'POSTCARD_RECEIVED',
          title: '새 엽서가 도착했어요',
          message: '당신의 순간에 따뜻한 답장이 도착했어요.',
          targetType: 'POSTCARD',
          targetId: 'postcard-id',
          isRead: false,
          createdAt: DateTime.now(),
        ),
      ],
      unreadCount: 1,
      nextCursor: null,
      hasNext: false,
    );
  }

  @override
  Future<AppNotification> markAsRead(String notificationId) {
    throw UnimplementedError();
  }

  @override
  Future<void> markAllAsRead() {
    throw UnimplementedError();
  }
}
