import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/notification_data_providers.dart';
import '../../domain/entities/app_notification.dart';
import 'notification_list_state.dart';
import '../providers/unread_notification_count_provider.dart';

final notificationListViewModelProvider =
    AsyncNotifierProvider<NotificationListViewModel, NotificationListState>(
      NotificationListViewModel.new,
    );

final class NotificationListViewModel
    extends AsyncNotifier<NotificationListState> {
  static const pageSize = 20;

  final _markingAsReadIds = <String>{};
  var _isMarkingAllAsRead = false;

  bool get _isMutatingReadState =>
      _markingAsReadIds.isNotEmpty || _isMarkingAllAsRead;

  @override
  Future<NotificationListState> build() {
    ref.watch(notificationRepositoryProvider);

    return _fetchFirstPage(unreadOnly: false);
  }

  Future<void> toggleUnreadOnly() async {
    if (state.isLoading || _isMutatingReadState) return;

    final current = state.value;
    if (current == null || current.isLoadingMore) return;

    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _fetchFirstPage(unreadOnly: !current.unreadOnly),
    );
  }

  Future<void> refresh() async {
    if (_isMutatingReadState) return;

    final unreadOnly = state.value?.unreadOnly ?? false;

    state = await AsyncValue.guard(
      () => _fetchFirstPage(unreadOnly: unreadOnly),
    );
  }

  Future<bool> loadMore() async {
    final current = state.value;

    if (current == null ||
        _isMutatingReadState ||
        current.isLoadingMore ||
        !current.hasNext ||
        current.nextCursor == null) {
      return true;
    }

    state = AsyncData(current.copyWith(isLoadingMore: true));

    try {
      final repository = ref.read(notificationRepositoryProvider);
      final page = await repository.getNotifications(
        unreadOnly: current.unreadOnly,
        size: pageSize,
        cursor: current.nextCursor,
      );

      state = AsyncData(
        current.copyWith(
          items: _mergeById(current.items, page.items),
          unreadCount: page.unreadCount,
          nextCursor: page.nextCursor,
          hasNext: page.hasNext,
          isLoadingMore: false,
        ),
      );
      ref
          .read(unreadNotificationCountProvider.notifier)
          .setCount(page.unreadCount);
      return true;
    } on Object {
      state = AsyncData(current.copyWith(isLoadingMore: false));
      return false;
    }
  }

  Future<bool> markAsRead(String notificationId) async {
    final current = state.value;
    if (current == null) return false;

    final index = current.items.indexWhere((item) => item.id == notificationId);
    if (index == -1) return false;

    final notification = current.items[index];
    if (notification.isRead) return true;
    if (!_markingAsReadIds.add(notificationId)) return true;

    final optimisticItems = current.unreadOnly
        ? current.items.where((item) => item.id != notificationId).toList()
        : current.items
              .map(
                (item) => item.id == notificationId
                    ? item.copyWith(isRead: true)
                    : item,
              )
              .toList();

    state = AsyncData(
      current.copyWith(
        items: optimisticItems,
        unreadCount: current.unreadCount > 0 ? current.unreadCount - 1 : 0,
      ),
    );
    ref
        .read(unreadNotificationCountProvider.notifier)
        .setCount(current.unreadCount > 0 ? current.unreadCount - 1 : 0);

    try {
      final repository = ref.read(notificationRepositoryProvider);
      final updated = await repository.markAsRead(notificationId);
      final latest = state.value;

      if (latest != null && !latest.unreadOnly) {
        state = AsyncData(
          latest.copyWith(
            items: latest.items
                .map((item) => item.id == updated.id ? updated : item)
                .toList(),
          ),
        );
      }
      return true;
    } on Object {
      state = AsyncData(current);
      ref
          .read(unreadNotificationCountProvider.notifier)
          .setCount(current.unreadCount);
      return false;
    } finally {
      _markingAsReadIds.remove(notificationId);
    }
  }

  Future<bool> markAllAsRead() async {
    final current = state.value;
    if (current == null) return false;
    if (current.unreadCount == 0) return true;
    if (_isMutatingReadState) return true;

    _isMarkingAllAsRead = true;
    final optimisticItems = current.unreadOnly
        ? <AppNotification>[]
        : current.items.map((item) => item.copyWith(isRead: true)).toList();

    state = AsyncData(current.copyWith(items: optimisticItems, unreadCount: 0));
    ref.read(unreadNotificationCountProvider.notifier).setCount(0);

    try {
      final repository = ref.read(notificationRepositoryProvider);
      await repository.markAllAsRead();
      return true;
    } on Object {
      state = AsyncData(current);
      ref
          .read(unreadNotificationCountProvider.notifier)
          .setCount(current.unreadCount);
      return false;
    } finally {
      _isMarkingAllAsRead = false;
    }
  }

  List<AppNotification> _mergeById(
    List<AppNotification> current,
    List<AppNotification> next,
  ) {
    final result = [...current];
    final existingIds = current.map((item) => item.id).toSet();

    for (final item in next) {
      if (existingIds.add(item.id)) {
        result.add(item);
      }
    }

    return result;
  }

  Future<NotificationListState> _fetchFirstPage({
    required bool unreadOnly,
  }) async {
    final repository = ref.read(notificationRepositoryProvider);
    final page = await repository.getNotifications(
      unreadOnly: unreadOnly,
      size: pageSize,
    );
    ref
        .read(unreadNotificationCountProvider.notifier)
        .setCount(page.unreadCount);

    return NotificationListState(
      items: page.items,
      unreadCount: page.unreadCount,
      nextCursor: page.nextCursor,
      hasNext: page.hasNext,
      unreadOnly: unreadOnly,
    );
  }
}
