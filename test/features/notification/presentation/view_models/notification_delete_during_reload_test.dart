import 'dart:async';

import 'package:dalm/features/notification/data/providers/notification_data_providers.dart';
import 'package:dalm/features/notification/domain/entities/app_notification.dart';
import 'package:dalm/features/notification/domain/entities/notification_page.dart';
import 'package:dalm/features/notification/domain/repositories/notification_repository.dart';
import 'package:dalm/features/notification/presentation/view_models/notification_list_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('다시 받는 중에 지운 알림은 그 요청이 실패해도 되살아나지 않는다', () async {
    final repository = _PendingRepository();
    final container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [notificationRepositoryProvider.overrideWithValue(repository)],
    );
    container.listen(notificationListViewModelProvider, (_, _) {});
    repository.requests[0].complete(
      NotificationPage(
        items: [_notification('지운 알림'), _notification('남은 알림')],
        unreadCount: 2,
        nextCursor: null,
        hasNext: false,
      ),
    );
    await pumpEventQueue();

    container.invalidate(notificationListViewModelProvider);
    await pumpEventQueue();
    final deleted = await container
        .read(notificationListViewModelProvider.notifier)
        .deleteNotification('지운 알림');
    expect(deleted, isTrue);
    repository.requests[1].completeError(Exception('timeout'));
    await pumpEventQueue();

    final state = container.read(notificationListViewModelProvider).value!;
    expect([for (final item in state.items) item.id], ['남은 알림']);
  });
}

AppNotification _notification(String id) => AppNotification(
  id: id,
  type: 'MATCHED',
  title: id,
  message: '',
  targetType: null,
  targetId: null,
  isRead: false,
  createdAt: DateTime.utc(2026, 12, 23),
);

class _PendingRepository implements NotificationRepository {
  final requests = <Completer<NotificationPage>>[];

  @override
  Future<NotificationPage> getNotifications({
    bool unreadOnly = false,
    int size = 20,
    String? cursor,
  }) {
    requests.add(Completer());
    return requests.last.future;
  }

  @override
  Future<void> deleteNotification(String id) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
