import 'dart:async';

import 'package:dalm/core/storage/token_storage_provider.dart';
import 'package:dalm/features/notification/data/providers/notification_data_providers.dart';
import 'package:dalm/features/notification/domain/entities/app_notification.dart';
import 'package:dalm/features/notification/domain/entities/notification_page.dart';
import 'package:dalm/features/notification/domain/repositories/notification_repository.dart';
import 'package:dalm/features/notification/presentation/view_models/notification_list_state.dart';
import 'package:dalm/features/notification/presentation/view_models/notification_list_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('최초 구독 시 알림 20개를 조회해 상태로 저장한다', () async {
    final repository = _FakeNotificationRepository();
    final container = ProviderContainer(
      overrides: [notificationRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    final result = await container.read(
      notificationListViewModelProvider.future,
    );

    expect(repository.receivedSize, 20);
    expect(repository.receivedUnreadOnly, isFalse);
    expect(repository.receivedCursor, isNull);
    expect(result.items.single.id, 'notification-id');
    expect(result.unreadCount, 1);
    expect(result.nextCursor, 'next-cursor');
    expect(result.hasNext, isTrue);
  });

  test('필터 변경과 새로고침은 cursor 없이 첫 페이지를 조회한다', () async {
    final repository = _FakeNotificationRepository();
    final container = ProviderContainer(
      overrides: [notificationRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    await container.read(notificationListViewModelProvider.future);
    await container
        .read(notificationListViewModelProvider.notifier)
        .setUnreadOnly(true);

    expect(repository.receivedUnreadOnly, isTrue);
    expect(repository.receivedCursor, isNull);
    expect(
      container.read(notificationListViewModelProvider).requireValue.unreadOnly,
      isTrue,
    );

    await container.read(notificationListViewModelProvider.notifier).refresh();

    expect(repository.receivedUnreadOnly, isTrue);
    expect(repository.receivedCursor, isNull);
    expect(repository.callCount, 3);
  });

  test('다음 cursor로 조회한 알림을 중복 없이 기존 목록에 추가한다', () async {
    final repository = _FakeNotificationRepository();
    final container = ProviderContainer(
      overrides: [notificationRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    await container.read(notificationListViewModelProvider.future);
    final succeeded = await container
        .read(notificationListViewModelProvider.notifier)
        .loadMore();
    final result = container
        .read(notificationListViewModelProvider)
        .requireValue;

    expect(succeeded, isTrue);
    expect(repository.receivedCursor, 'next-cursor');
    expect(result.items.map((item) => item.id), [
      'notification-id',
      'notification-id-2',
    ]);
    expect(result.nextCursor, isNull);
    expect(result.hasNext, isFalse);
    expect(result.isLoadingMore, isFalse);
  });

  test('개별 알림을 읽음 처리하고 읽지 않은 개수를 감소시킨다', () async {
    final repository = _FakeNotificationRepository();
    final container = ProviderContainer(
      overrides: [notificationRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    await container.read(notificationListViewModelProvider.future);
    final succeeded = await container
        .read(notificationListViewModelProvider.notifier)
        .markAsRead('notification-id');
    final result = container
        .read(notificationListViewModelProvider)
        .requireValue;

    expect(succeeded, isTrue);
    expect(repository.markAsReadCallCount, 1);
    expect(result.items.single.isRead, isTrue);
    expect(result.unreadCount, 0);

    await container
        .read(notificationListViewModelProvider.notifier)
        .markAsRead('notification-id');
    expect(repository.markAsReadCallCount, 1);
  });

  test('모든 알림을 읽음 처리하고 읽지 않은 개수를 0으로 만든다', () async {
    final repository = _FakeNotificationRepository();
    final container = ProviderContainer(
      overrides: [notificationRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    await container.read(notificationListViewModelProvider.future);
    final succeeded = await container
        .read(notificationListViewModelProvider.notifier)
        .markAllAsRead();
    final result = container
        .read(notificationListViewModelProvider)
        .requireValue;

    expect(succeeded, isTrue);
    expect(repository.markAllAsReadCallCount, 1);
    expect(result.items.every((item) => item.isRead), isTrue);
    expect(result.unreadCount, 0);
  });

  test('삭제 응답을 기다리는 동안 전체 읽음을 성공으로 처리하지 않는다', () async {
    final deletion = Completer<void>();
    final repository = _FakeNotificationRepository()
      ..pendingDelete = deletion.future;
    final container = ProviderContainer(
      overrides: [notificationRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    await container.read(notificationListViewModelProvider.future);
    final notifier = container.read(notificationListViewModelProvider.notifier);
    final deleteResult = notifier.deleteNotification('notification-id');

    expect(await notifier.markAllAsRead(), isFalse);
    expect(repository.markAllAsReadCallCount, 0);

    deletion.completeError(StateError('삭제 실패'));
    expect(await deleteResult, isFalse);
    expect(await notifier.markAllAsRead(), isTrue);
    expect(repository.markAllAsReadCallCount, 1);
  });

  test('다시 불러오지 못하면 보던 목록과 탭을 그대로 둔다', () async {
    final repository = _FakeNotificationRepository();
    final container = ProviderContainer(
      overrides: [notificationRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(
      notificationListViewModelProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);
    AsyncValue<NotificationListState> state() => subscription.read();

    await container.read(notificationListViewModelProvider.future);
    final notifier = container.read(notificationListViewModelProvider.notifier);
    repository.failList = true;

    // 당겨서 새로고침
    expect(await notifier.refresh(), isFalse);
    expect(state().hasError, isFalse);
    expect(state().requireValue.items.single.id, 'notification-id');

    // 탭 바꾸기
    expect(await notifier.setUnreadOnly(true), isFalse);
    expect(state().hasError, isFalse);
    expect(state().requireValue.unreadOnly, isFalse);
    expect(state().requireValue.items.single.id, 'notification-id');

    // 푸시를 받아 목록을 버리고 다시 불러오기
    container.invalidate(notificationListViewModelProvider);
    await container.read(notificationListViewModelProvider.future);
    expect(state().hasError, isFalse);
    expect(state().isLoading, isFalse);
    expect(state().requireValue.items.single.id, 'notification-id');
  });

  test('푸시를 받아 다시 불러와도 안 읽음 탭에 머문다', () async {
    final repository = _FakeNotificationRepository();
    final container = ProviderContainer(
      overrides: [notificationRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    await container.read(notificationListViewModelProvider.future);
    await container
        .read(notificationListViewModelProvider.notifier)
        .setUnreadOnly(true);
    container.invalidate(notificationListViewModelProvider);
    final result = await container.read(
      notificationListViewModelProvider.future,
    );

    expect(repository.callCount, 3);
    expect(repository.receivedUnreadOnly, isTrue);
    expect(result.unreadOnly, isTrue);
  });

  test('계정이 바뀐 뒤 불러오지 못하면 앞 계정의 알림을 이어 보여 주지 않는다', () async {
    final repository = _FakeNotificationRepository();
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        // 앱에서도 계정이 바뀌면 저장소가 새로 만들어진다.
        notificationRepositoryProvider.overrideWith((ref) {
          ref.watch(accountSessionProvider);
          return _ForwardingRepository(repository);
        }),
      ],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(
      notificationListViewModelProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);

    await container.read(notificationListViewModelProvider.future);
    repository.failList = true;
    container.read(accountSessionProvider.notifier).reset();
    await expectLater(
      container.read(notificationListViewModelProvider.future),
      throwsA(isA<StateError>()),
    );

    expect(subscription.read(), isA<AsyncError<NotificationListState>>());
  });
}

/// 계정이 바뀔 때마다 다른 저장소 객체가 되게 감싼다.
final class _ForwardingRepository implements NotificationRepository {
  _ForwardingRepository(this._inner);

  final NotificationRepository _inner;

  @override
  Future<NotificationPage> getNotifications({
    bool unreadOnly = false,
    int size = 20,
    String? cursor,
  }) => _inner.getNotifications(
    unreadOnly: unreadOnly,
    size: size,
    cursor: cursor,
  );

  @override
  Future<AppNotification> markAsRead(String notificationId) =>
      _inner.markAsRead(notificationId);

  @override
  Future<void> deleteNotification(String notificationId) =>
      _inner.deleteNotification(notificationId);

  @override
  Future<void> markAllAsRead() => _inner.markAllAsRead();
}

final class _FakeNotificationRepository implements NotificationRepository {
  bool? receivedUnreadOnly;
  int? receivedSize;
  String? receivedCursor;
  int callCount = 0;
  int markAsReadCallCount = 0;
  int markAllAsReadCallCount = 0;
  Future<void>? pendingDelete;
  bool failList = false;

  @override
  Future<NotificationPage> getNotifications({
    bool unreadOnly = false,
    int size = 20,
    String? cursor,
  }) async {
    callCount++;
    receivedUnreadOnly = unreadOnly;
    receivedSize = size;
    receivedCursor = cursor;
    if (failList) throw StateError('연결 끊김');

    if (cursor != null) {
      return NotificationPage(
        items: [
          _notification('notification-id'),
          _notification('notification-id-2'),
        ],
        unreadCount: 2,
        nextCursor: null,
        hasNext: false,
      );
    }

    return NotificationPage(
      items: [_notification('notification-id')],
      unreadCount: 1,
      nextCursor: 'next-cursor',
      hasNext: true,
    );
  }

  @override
  Future<AppNotification> markAsRead(String notificationId) async {
    markAsReadCallCount++;
    return _notification(notificationId).copyWith(isRead: true);
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    await pendingDelete;
  }

  @override
  Future<void> markAllAsRead() async {
    markAllAsReadCallCount++;
  }
}

AppNotification _notification(String id) {
  return AppNotification(
    id: id,
    type: 'POSTCARD_RECEIVED',
    title: '새 엽서가 도착했어요',
    message: '당신의 순간에 따뜻한 답장이 도착했어요.',
    targetType: 'POSTCARD',
    targetId: 'postcard-id',
    isRead: false,
    createdAt: DateTime.utc(2026, 12, 5, 12),
  );
}
