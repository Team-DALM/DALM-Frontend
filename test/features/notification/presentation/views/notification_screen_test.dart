import 'package:dalm/features/notification/data/providers/notification_data_providers.dart';
import 'package:dalm/features/notification/domain/entities/app_notification.dart';
import 'package:dalm/features/notification/domain/entities/notification_page.dart';
import 'package:dalm/features/notification/domain/repositories/notification_repository.dart';
import 'package:dalm/features/notification/presentation/views/notification_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final unreadMarker = find.byWidgetPredicate(
    (widget) => widget is Semantics && widget.properties.label == '읽지 않음',
  );
  testWidgets('기기 날짜별로 묶고 안 읽은 알림만 카드와 점을 표시한다', (tester) async {
    await _openScreen(tester, _FakeNotificationRepository());

    expect(find.text('오늘'), findsOneWidget);
    expect(find.text('어제'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(unreadMarker, findsOneWidget);
    expect(find.byIcon(Icons.mail_outline_rounded), findsOneWidget);
    expect(find.byIcon(Icons.search_rounded), findsOneWidget);

    await tester.tap(find.text('안 읽음'));
    await tester.pumpAndSettle();
    expect(find.text('오늘'), findsOneWidget);
    expect(find.text('어제'), findsNothing);
    expect(find.text('탐색을 시작했어요'), findsNothing);

    await tester.tap(find.text('모두 읽음'));
    await tester.pumpAndSettle();
    expect(find.text('새 알림을 모두 확인했어요.'), findsOneWidget);
    await tester.tap(find.text('전체 알림 보기'));
    await tester.pumpAndSettle();
    expect(find.text('어제'), findsOneWidget);
    expect(unreadMarker, findsNothing);
  });

  testWidgets('삭제에 실패하면 표시를 유지하고 성공하면 새로고침 후에도 빠진다', (tester) async {
    final repository = _FakeNotificationRepository()..failDelete = true;
    await _openScreen(tester, repository);

    final envelope = find.byKey(const ValueKey('dismiss-postcard'));
    await tester.drag(envelope, const Offset(-700, 0));
    await tester.pumpAndSettle();
    expect(find.text('알림을 삭제하지 못했어요. 다시 시도해주세요.'), findsOneWidget);
    expect(find.text('새 엽서가 도착했어요'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    repository.failDelete = false;
    await tester.drag(envelope, const Offset(-700, 0));
    await tester.pumpAndSettle();
    expect(repository.deletedIds, ['postcard']);
    expect(find.text('새 엽서가 도착했어요'), findsNothing);
    expect(find.text('오늘'), findsNothing);
    expect(find.text('1'), findsNothing);
    expect(find.text('어제'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, 350));
    await tester.pumpAndSettle();
    expect(repository.requestCount, greaterThan(1));
    expect(find.text('새 엽서가 도착했어요'), findsNothing);
  });
}

Future<void> _openScreen(
  WidgetTester tester,
  _FakeNotificationRepository repository,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [notificationRepositoryProvider.overrideWithValue(repository)],
      child: const MaterialApp(home: NotificationScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

final class _FakeNotificationRepository implements NotificationRepository {
  _FakeNotificationRepository() {
    final now = DateTime.now();
    _items = [
      AppNotification(
        id: 'postcard',
        type: 'POSTCARD_RECEIVED',
        title: '새 엽서가 도착했어요',
        message: '당신의 순간에 따뜻한 답장이 도착했어요.',
        targetType: 'POSTCARD',
        targetId: 'postcard-id',
        isRead: false,
        createdAt: now,
      ),
      AppNotification(
        id: 'search',
        type: 'VALIDATION_PASSED',
        title: '탐색을 시작했어요',
        message: '닮은 장면을 찾고 있어요.',
        targetType: null,
        targetId: null,
        isRead: true,
        createdAt: DateTime(now.year, now.month, now.day - 1, 23, 59),
      ),
    ];
  }

  late List<AppNotification> _items;
  final deletedIds = <String>[];
  bool failDelete = false;
  int requestCount = 0;

  @override
  Future<NotificationPage> getNotifications({
    bool unreadOnly = false,
    int size = 20,
    String? cursor,
  }) async {
    requestCount++;
    final unread = _items.where((item) => !item.isRead).toList();
    return NotificationPage(
      items: unreadOnly ? unread : List.of(_items),
      unreadCount: unread.length,
      nextCursor: null,
      hasNext: false,
    );
  }

  @override
  Future<AppNotification> markAsRead(String notificationId) {
    throw UnimplementedError();
  }

  @override
  Future<void> markAllAsRead() async {
    _items = _items.map((item) => item.copyWith(isRead: true)).toList();
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    if (failDelete) throw StateError('삭제 실패');
    deletedIds.add(notificationId);
    _items.removeWhere((item) => item.id == notificationId);
  }
}
