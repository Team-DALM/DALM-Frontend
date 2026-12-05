import '../../domain/entities/app_notification.dart';

const _unset = Object();

final class NotificationListState {
  const NotificationListState({
    required this.items,
    required this.unreadCount,
    required this.nextCursor,
    required this.hasNext,
    this.unreadOnly = false,
    this.isLoadingMore = false,
  });

  final List<AppNotification> items;
  final int unreadCount;
  final String? nextCursor;
  final bool hasNext;
  final bool unreadOnly;
  final bool isLoadingMore;

  NotificationListState copyWith({
    List<AppNotification>? items,
    int? unreadCount,
    Object? nextCursor = _unset,
    bool? hasNext,
    bool? unreadOnly,
    bool? isLoadingMore,
  }) {
    return NotificationListState(
      items: items ?? this.items,
      unreadCount: unreadCount ?? this.unreadCount,
      nextCursor: identical(nextCursor, _unset)
          ? this.nextCursor
          : nextCursor as String?,
      hasNext: hasNext ?? this.hasNext,
      unreadOnly: unreadOnly ?? this.unreadOnly,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}
