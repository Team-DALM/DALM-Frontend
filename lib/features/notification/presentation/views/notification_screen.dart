import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_palette.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/features/notification/domain/entities/app_notification.dart';
import 'package:dalm/features/notification/presentation/routes/notification_target_location.dart';
import 'package:dalm/features/notification/presentation/view_models/notification_list_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({super.key});

  @override
  ConsumerState<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;
    if (position.pixels < position.maxScrollExtent - 200) return;

    _loadMore();
  }

  Future<void> _loadMore() async {
    final succeeded = await ref
        .read(notificationListViewModelProvider.notifier)
        .loadMore();

    if (!succeeded && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('알림을 더 불러오지 못했어요.')));
    }
  }

  Future<void> _openNotification(AppNotification notification) async {
    final location = notificationTargetLocation(notification);
    final read = notification.isRead
        ? Future.value(true)
        : ref
              .read(notificationListViewModelProvider.notifier)
              .markAsRead(notification.id);

    if (location != null) {
      await context.push<void>(location);
    }

    if (!await read && mounted) {
      _showErrorSnackBar('알림을 읽음 처리하지 못했어요.');
    }
  }

  Future<void> _markAllAsRead() async {
    final succeeded = await ref
        .read(notificationListViewModelProvider.notifier)
        .markAllAsRead();

    if (!succeeded && mounted) {
      _showErrorSnackBar('모든 알림을 읽음 처리하지 못했어요.');
    }
  }

  Future<bool> _deleteNotification(AppNotification notification) async {
    final succeeded = await ref
        .read(notificationListViewModelProvider.notifier)
        .deleteNotification(notification.id);
    if (!succeeded && mounted) {
      _showErrorSnackBar('알림을 삭제하지 못했어요. 다시 시도해주세요.');
    }
    return succeeded;
  }

  void _setUnreadOnly(bool unreadOnly) {
    ref
        .read(notificationListViewModelProvider.notifier)
        .setUnreadOnly(unreadOnly);
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final notificationState = ref.watch(notificationListViewModelProvider);
    final data = notificationState.value;
    final isLoading = notificationState.isLoading && data == null;

    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: '알림',
        showBackButton: true,
        leadingWidth: 44,
        actionLabel: (data?.unreadCount ?? 0) > 0 ? '모두 읽음' : null,
        infoLabel: (data?.unreadCount ?? 0) == 0 ? '모두 읽음' : null,
        onActionPressed: _markAllAsRead,
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            _NotificationToolbar(
              isLoading: isLoading,
              unreadCount: data?.unreadCount ?? 0,
              showUnreadOnly: data?.unreadOnly ?? false,
              onFilterChanged: _setUnreadOnly,
            ),
            Expanded(
              child: notificationState.when(
                loading: () => const _NotificationSkeletonList(),
                error: (error, stackTrace) => _NotificationErrorView(
                  onRetry: () {
                    ref.invalidate(notificationListViewModelProvider);
                  },
                ),
                data: (state) => state.items.isEmpty
                    ? _RefreshableEmptyNotificationView(
                        unreadOnly: state.unreadOnly,
                        onShowAll: () => _setUnreadOnly(false),
                        onRefresh: () => ref
                            .read(notificationListViewModelProvider.notifier)
                            .refresh(),
                      )
                    : _NotificationList(
                        notifications: state.items,
                        controller: _scrollController,
                        isLoadingMore: state.isLoadingMore,
                        onNotificationPressed: _openNotification,
                        onNotificationDeleted: _deleteNotification,
                        onRefresh: () => ref
                            .read(notificationListViewModelProvider.notifier)
                            .refresh(),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationList extends StatelessWidget {
  const _NotificationList({
    required this.notifications,
    required this.controller,
    required this.isLoadingMore,
    required this.onNotificationPressed,
    required this.onNotificationDeleted,
    required this.onRefresh,
  });

  final List<AppNotification> notifications;
  final ScrollController controller;
  final bool isLoadingMore;
  final ValueChanged<AppNotification> onNotificationPressed;
  final Future<bool> Function(AppNotification) onNotificationDeleted;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final rowIndices = {
      for (final (index, notification) in notifications.indexed)
        ValueKey(notification.id): index,
    };
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: notifications.length + (isLoadingMore ? 1 : 0),
        findChildIndexCallback: (key) => rowIndices[key],
        itemBuilder: (context, index) {
          if (index == notifications.length) return const _LoadMoreIndicator();

          final notification = notifications[index];
          final createdAt = notification.createdAt.toLocal();
          final startsDay =
              index == 0 ||
              !DateUtils.isSameDay(
                notifications[index - 1].createdAt.toLocal(),
                createdAt,
              );
          return Column(
            key: ValueKey(notification.id),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (startsDay)
                Semantics(
                  header: true,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(6, 13, 6, 8),
                    child: Text(
                      _dateHeading(createdAt, now),
                      style: DalmTypography.caption.copyWith(
                        color: DalmColors.textWarm,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              _NotificationItem(
                notification: notification,
                timestamp: _formatTime(createdAt, now),
                onPressed: () => onNotificationPressed(notification),
                onDelete: () => onNotificationDeleted(notification),
              ),
            ],
          );
        },
      ),
    );
  }

  String _dateHeading(DateTime date, DateTime now) {
    if (DateUtils.isSameDay(date, now)) return '오늘';
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    if (DateUtils.isSameDay(date, yesterday)) return '어제';
    final monthDay = '${date.month}월 ${date.day}일';
    return date.year == now.year ? monthDay : '${date.year}년 $monthDay';
  }

  String _formatTime(DateTime date, DateTime now) {
    if (!DateUtils.isSameDay(date, now)) {
      final hour = date.hour.toString().padLeft(2, '0');
      final minute = date.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    }
    final elapsed = now.difference(date);
    if (elapsed.inMinutes < 1) return '방금 전';
    if (elapsed.inHours < 1) return '${elapsed.inMinutes}분 전';
    return '${elapsed.inHours}시간 전';
  }
}

class _LoadMoreIndicator extends StatelessWidget {
  const _LoadMoreIndicator();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 20),
      child: Center(
        child: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: DalmColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _RefreshableEmptyNotificationView extends StatelessWidget {
  const _RefreshableEmptyNotificationView({
    required this.unreadOnly,
    required this.onRefresh,
    required this.onShowAll,
  });

  final bool unreadOnly;
  final Future<void> Function() onRefresh;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: _EmptyNotificationView(
              unreadOnly: unreadOnly,
              onShowAll: onShowAll,
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationSkeletonList extends StatelessWidget {
  const _NotificationSkeletonList();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      separatorBuilder: (context, index) => const Divider(
        height: 1,
        thickness: 1,
        indent: 38,
        endIndent: 20,
        color: DalmColors.border,
      ),
      itemBuilder: (context, index) => const _NotificationSkeletonItem(),
    );
  }
}

class _NotificationSkeletonItem extends StatefulWidget {
  const _NotificationSkeletonItem();

  @override
  State<_NotificationSkeletonItem> createState() =>
      _NotificationSkeletonItemState();
}

class _NotificationSkeletonItemState extends State<_NotificationSkeletonItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _opacity = Tween<double>(
      begin: 0.35,
      end: 0.75,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: const Padding(
        padding: EdgeInsets.fromLTRB(38, 18, 20, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _SkeletonBlock(width: double.infinity, height: 14),
                ),
                SizedBox(width: 48),
                _SkeletonBlock(width: 38, height: 11),
              ],
            ),
            SizedBox(height: 10),
            _SkeletonBlock(width: 220, height: 12),
          ],
        ),
      ),
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: DalmColors.border,
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
      ),
    );
  }
}

class _NotificationToolbar extends StatelessWidget {
  const _NotificationToolbar({
    required this.isLoading,
    required this.unreadCount,
    required this.showUnreadOnly,
    required this.onFilterChanged,
  });

  final bool isLoading;
  final int unreadCount;
  final bool showUnreadOnly;
  final ValueChanged<bool> onFilterChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
    child: Row(
      children: [
        _NotificationFilter(
          label: '전체',
          selected: !showUnreadOnly,
          onPressed: isLoading ? null : () => onFilterChanged(false),
        ),
        const SizedBox(width: 6),
        _NotificationFilter(
          label: '안 읽음',
          count: unreadCount,
          selected: showUnreadOnly,
          onPressed: isLoading ? null : () => onFilterChanged(true),
        ),
      ],
    ),
  );
}

class _NotificationFilter extends StatelessWidget {
  const _NotificationFilter({
    required this.label,
    required this.selected,
    required this.onPressed,
    this.count = 0,
  });

  final String label;
  final bool selected;
  final VoidCallback? onPressed;
  final int count;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        backgroundColor: selected ? DalmColors.border : null,
        foregroundColor: selected
            ? DalmColors.textPrimary
            : DalmColors.textWarm,
        textStyle: DalmTypography.bodyBold,
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          if (count > 0) ...[
            const SizedBox(width: 5),
            Text(
              '$count',
              style: const TextStyle(color: DalmColors.secondaryAction),
            ),
          ],
        ],
      ),
    ),
  );
}

class _NotificationItem extends StatelessWidget {
  const _NotificationItem({
    required this.notification,
    required this.timestamp,
    required this.onPressed,
    required this.onDelete,
  });

  final AppNotification notification;
  final String timestamp;
  final VoidCallback onPressed;
  final Future<bool> Function() onDelete;

  @override
  Widget build(BuildContext context) {
    final unread = !notification.isRead;
    final (icon, iconBackground, iconColor) = switch (notification.type
        .toUpperCase()) {
      'POSTCARD_RECEIVED' => (
        Icons.mail_outline_rounded,
        DalmPalette.coralSoft,
        const Color(0xFF8D4A37),
      ),
      'MATCHED' => (
        Icons.photo_outlined,
        DalmPalette.brandBlueSoft,
        DalmColors.secondaryAction,
      ),
      'VALIDATION_PASSED' || 'PHOTO_REJECTED' || 'SEARCH_EXPIRED' => (
        Icons.search_rounded,
        DalmColors.border,
        DalmColors.textWarm,
      ),
      _ => (
        Icons.notifications_none_rounded,
        DalmColors.border,
        DalmColors.textWarm,
      ),
    };
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
      side: unread
          ? const BorderSide(color: DalmColors.border)
          : BorderSide.none,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        border: unread
            ? null
            : const Border(bottom: BorderSide(color: DalmColors.border)),
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: unread ? 5 : 0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Dismissible(
            key: ValueKey('dismiss-${notification.id}'),
            direction: DismissDirection.endToStart,
            resizeDuration: null,
            dismissThresholds: const {DismissDirection.endToStart: 0.42},
            confirmDismiss: (_) => onDelete(),
            background: const ColoredBox(
              color: Color(0xFFA44636),
              child: Padding(
                padding: EdgeInsetsDirectional.only(end: 18),
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.delete_outline_rounded,
                        color: DalmColors.textInverse,
                        size: 20,
                      ),
                      SizedBox(width: 6),
                      Text(
                        '삭제',
                        style: TextStyle(color: DalmColors.textInverse),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            child: Semantics(
              customSemanticsActions: {
                const CustomSemanticsAction(label: '알림 삭제'): () {
                  onDelete();
                },
              },
              child: Material(
                color: unread ? DalmColors.surfaceMuted : DalmColors.background,
                shape: shape,
                child: InkWell(
                  onTap: onPressed,
                  customBorder: shape,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 72),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 12,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ExcludeSemantics(
                            child: CircleAvatar(
                              radius: 18,
                              backgroundColor: iconBackground,
                              foregroundColor: iconColor,
                              child: Icon(icon, size: 18),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  notification.title,
                                  style: DalmTypography.body.copyWith(
                                    color: DalmColors.textPrimary,
                                    fontWeight: unread
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  notification.message,
                                  style: DalmTypography.caption.copyWith(
                                    color: DalmColors.textWarm,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                timestamp,
                                style: DalmTypography.caption.copyWith(
                                  color: DalmColors.textWarm,
                                  fontSize: 11,
                                ),
                              ),
                              if (unread)
                                Padding(
                                  padding: const EdgeInsets.only(top: 7),
                                  child: Semantics(
                                    label: '읽지 않음',
                                    child: const DecoratedBox(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: DalmColors.secondaryAction,
                                      ),
                                      child: SizedBox.square(dimension: 6),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationErrorView extends StatelessWidget {
  const _NotificationErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '알림을 불러오지 못했어요.',
              style: DalmTypography.body.copyWith(
                color: DalmColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            TextButton(onPressed: onRetry, child: const Text('다시 시도')),
          ],
        ),
      ),
    );
  }
}

class _EmptyNotificationView extends StatelessWidget {
  const _EmptyNotificationView({
    required this.unreadOnly,
    required this.onShowAll,
  });

  final bool unreadOnly;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.notifications_none_rounded,
              size: 40,
              color: DalmColors.textDisabled,
            ),
            const SizedBox(height: 16),
            Text(
              unreadOnly ? '새 알림을 모두 확인했어요.' : '아직 도착한 알림이 없어요.',
              style: DalmTypography.body.copyWith(
                color: DalmColors.textSecondary,
              ),
            ),
            if (unreadOnly)
              TextButton(onPressed: onShowAll, child: const Text('전체 알림 보기')),
          ],
        ),
      ),
    );
  }
}
