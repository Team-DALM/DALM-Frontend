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
  Future<NotificationListState> build() async {
    ref.watch(notificationRepositoryProvider);

    // 보던 목록이 있는 채로 다시 불러오는 중(푸시를 받았을 때 등)이면 고른 탭을 지키고,
    // 실패해도 목록을 지우지 않는다. 계정이 바뀌었을 때는 AsyncLoading이라 이어 쓰지 않는다.
    final shown = state.asData?.value;
    try {
      return await _fetchFirstPage(unreadOnly: shown?.unreadOnly ?? false);
    } on Object {
      if (shown == null) rethrow;
      return (state.value ?? shown).copyWith(isLoadingMore: false);
    }
  }

  /// 탭을 바꾼다. 불러오지 못하면 보던 탭으로 되돌리고 false를 돌려준다.
  Future<bool> setUnreadOnly(bool unreadOnly) async {
    if (state.isLoading || _isBusy) return true;

    final current = state.asData?.value;
    if (current == null ||
        current.isLoadingMore ||
        current.unreadOnly == unreadOnly) {
      return true;
    }

    state = const AsyncLoading();
    try {
      state = AsyncData(await _fetchFirstPage(unreadOnly: unreadOnly));
      return true;
    } on Object {
      state = AsyncData(current);
      return false;
    }
  }

  /// 첫 페이지부터 다시 불러온다. 실패하면 보던 목록을 그대로 두고 false를 돌려준다.
  Future<bool> refresh() async {
    if (_isBusy ||
        state.isLoading ||
        state.asData?.value.isLoadingMore == true) {
      return true;
    }
    final unreadOnly = state.asData?.value.unreadOnly ?? false;
    _isRefreshing = true;
    try {
      state = AsyncData(await _fetchFirstPage(unreadOnly: unreadOnly));
      return true;
    } on Object catch (error, stackTrace) {
      if (state is! AsyncData) state = AsyncError(error, stackTrace);
      return false;
    } finally {
      _isRefreshing = false;
    }
  }

  Future<bool> loadMore() async {
    final current = state.asData?.value;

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
    final current = state.asData?.value;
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
      final latest = state.asData?.value;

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
    final current = state.asData?.value;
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
      final latest = state.asData?.value;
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

    if (state.asData?.value case NotificationListState(
      items: [],
      hasNext: true,
    )) {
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
