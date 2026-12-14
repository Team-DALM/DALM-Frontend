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
  var _isDeleting = false;
  var _isRefreshing = false;

  bool get _isBusy =>
      _markingAsReadIds.isNotEmpty ||
      _isMarkingAllAsRead ||
      _isDeleting ||
      _isRefreshing;

  @override
  Future<NotificationListState> build() {
    ref.watch(notificationRepositoryProvider);

    return _fetchFirstPage(unreadOnly: false);
  }

  Future<void> setUnreadOnly(bool unreadOnly) async {
    if (state.isLoading || _isBusy) return;

    final current = state.value;
    if (current == null ||
        current.isLoadingMore ||
        current.unreadOnly == unreadOnly) {
      return;
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _fetchFirstPage(unreadOnly: unreadOnly),
    );
  }

  Future<void> refresh() async {
    if (_isBusy || state.isLoading || state.value?.isLoadingMore == true) {
      return;
    }
    final unreadOnly = state.value?.unreadOnly ?? false;
    _isRefreshing = true;
    try {
      state = await AsyncValue.guard(
        () => _fetchFirstPage(unreadOnly: unreadOnly),
      );
    } finally {
      _isRefreshing = false;
    }
  }

  Future<bool> loadMore() async {
    final current = state.value;

    if (current == null ||
        state.isLoading ||
        _isBusy ||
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
      _updateBadge(page.unreadCount);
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
    if (state.isLoading || current.isLoadingMore || _isBusy) {
      return false;
    }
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
    _updateBadge(current.unreadCount > 0 ? current.unreadCount - 1 : 0);

    try {
      final repository = ref.read(notificationRepositoryProvider);
      final updated = await repository.markAsRead(notificationId);
      final latest = state.value;

      if (latest != null && !latest.unreadOnly) {
        state = AsyncData(
          latest.copyWith(
            items: latest.items
                // 읽음 처리 응답에는 사진 주소가 없어, 목록에 있던 사진은 그대로 둔다.
                .map(
                  (item) => item.id == updated.id
                      ? item.copyWith(isRead: updated.isRead)
                      : item,
                )
                .toList(),
          ),
        );
      }
      return true;
    } on Object {
      state = AsyncData(current);
      _updateBadge(current.unreadCount);
      return false;
    } finally {
      _markingAsReadIds.remove(notificationId);
    }
  }

  Future<bool> markAllAsRead() async {
    final current = state.value;
    if (current == null || state.isLoading || current.isLoadingMore) {
      return false;
    }
    if (current.unreadCount == 0) return true;
    if (_isBusy) return false;

    _isMarkingAllAsRead = true;
    final optimisticItems = current.unreadOnly
        ? <AppNotification>[]
        : current.items.map((item) => item.copyWith(isRead: true)).toList();

    state = AsyncData(current.copyWith(items: optimisticItems, unreadCount: 0));
    _updateBadge(0);

    try {
      final repository = ref.read(notificationRepositoryProvider);
      await repository.markAllAsRead();
      return true;
    } on Object {
      state = AsyncData(current);
      _updateBadge(current.unreadCount);
      return false;
    } finally {
      _isMarkingAllAsRead = false;
    }
  }

  Future<bool> deleteNotification(String notificationId) async {
    final current = state.asData?.value;
    if (current == null || current.isLoadingMore || _isBusy) return false;
    final notification = current.items
        .where((item) => item.id == notificationId)
        .firstOrNull;
    if (notification == null) return false;

    _isDeleting = true;
    try {
      await ref
          .read(notificationRepositoryProvider)
          .deleteNotification(notificationId);
      if (!ref.mounted) return true;
      final latest = state.value;
      if (latest == null ||
          !latest.items.any((item) => item.id == notificationId)) {
        return true;
      }
      final count = notification.isRead || latest.unreadCount == 0
          ? latest.unreadCount
          : latest.unreadCount - 1;
      state = AsyncData(
        latest.copyWith(
          items: latest.items
              .where((item) => item.id != notificationId)
              .toList(),
          unreadCount: count,
        ),
      );
      _updateBadge(count);
    } on Object {
      return false;
    } finally {
      _isDeleting = false;
    }

    if (state.value case NotificationListState(items: [], hasNext: true)) {
      await refresh();
    }
    return true;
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

  void _updateBadge(int count) {
    if (ref.exists(unreadNotificationCountProvider)) {
      ref.read(unreadNotificationCountProvider.notifier).setCount(count);
    }
  }

  Future<NotificationListState> _fetchFirstPage({
    required bool unreadOnly,
  }) async {
    final repository = ref.read(notificationRepositoryProvider);
    final page = await repository.getNotifications(
      unreadOnly: unreadOnly,
      size: pageSize,
    );
    _updateBadge(page.unreadCount);

    return NotificationListState(
      items: page.items,
      unreadCount: page.unreadCount,
      nextCursor: page.nextCursor,
      hasNext: page.hasNext,
      unreadOnly: unreadOnly,
    );
  }
}
