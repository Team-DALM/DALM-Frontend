import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/features/notification/domain/entities/app_notification.dart';
import 'package:dalm/features/notification/presentation/routes/notification_target_location.dart';
import 'package:dalm/features/notification/presentation/view_models/notification_list_view_model.dart';
import 'package:flutter/material.dart';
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

  Future<void> _markAsRead(AppNotification notification) async {
    final succeeded = await ref
        .read(notificationListViewModelProvider.notifier)
        .markAsRead(notification.id);

    if (!mounted) return;

    if (!succeeded) {
      _showErrorSnackBar('알림을 읽음 처리하지 못했어요.');
      return;
    }

    final location = notificationTargetLocation(notification);
    if (location != null) context.push(location);
  }

  Future<void> _markAllAsRead() async {
    final succeeded = await ref
        .read(notificationListViewModelProvider.notifier)
        .markAllAsRead();

    if (!succeeded && mounted) {
      _showErrorSnackBar('모든 알림을 읽음 처리하지 못했어요.');
    }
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
        actionLabel: '모두 읽음',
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
              onFilterPressed: () {
                ref
                    .read(notificationListViewModelProvider.notifier)
                    .toggleUnreadOnly();
              },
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
                        onRefresh: () => ref
                            .read(notificationListViewModelProvider.notifier)
                            .refresh(),
                      )
                    : _NotificationList(
                        notifications: state.items,
                        controller: _scrollController,
                        isLoadingMore: state.isLoadingMore,
                        onNotificationPressed: _markAsRead,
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
    required this.onRefresh,
  });

  final List<AppNotification> notifications;
  final ScrollController controller;
  final bool isLoadingMore;
  final ValueChanged<AppNotification> onNotificationPressed;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        controller: controller,
        padding: EdgeInsets.zero,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: notifications.length + (isLoadingMore ? 1 : 0),
        separatorBuilder: (context, index) => const Divider(
          height: 1,
          thickness: 1,
          indent: 38,
          endIndent: 20,
          color: DalmColors.border,
        ),
        itemBuilder: (context, index) {
          if (index == notifications.length) {
            return const _LoadMoreIndicator();
          }

          final notification = notifications[index];
          return _NotificationItem(
            notification: notification,
            onPressed: () => onNotificationPressed(notification),
          );
        },
      ),
    );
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
  });

  final bool unreadOnly;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: _EmptyNotificationView(unreadOnly: unreadOnly),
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
  const _SkeletonBlock({
    required this.width,
    required this.height,
    this.radius = 4,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: DalmColors.border,
          borderRadius: BorderRadius.all(Radius.circular(radius)),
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
    required this.onFilterPressed,
  });

  final bool isLoading;
  final int unreadCount;
  final bool showUnreadOnly;
  final VoidCallback onFilterPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: DalmColors.border)),
      ),
      child: Row(
        children: isLoading
            ? const [
                _SkeletonBlock(width: 108, height: 14),
                Spacer(),
                _SkeletonBlock(width: 115, height: 36, radius: 18),
              ]
            : [
                Text(
                  '읽지 않은 알림',
                  style: DalmTypography.bodyBold.copyWith(
                    color: DalmColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '$unreadCount개',
                  style: DalmTypography.bodyBold.copyWith(
                    color: DalmColors.accentAction,
                  ),
                ),
                const Spacer(),
                _UnreadFilterButton(
                  isSelected: showUnreadOnly,
                  onPressed: onFilterPressed,
                ),
              ],
      ),
    );
  }
}

class _UnreadFilterButton extends StatelessWidget {
  const _UnreadFilterButton({
    required this.isSelected,
    required this.onPressed,
  });

  final bool isSelected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: isSelected
              ? DalmColors.primaryAction
              : Colors.transparent,
          foregroundColor: isSelected
              ? DalmColors.textInverse
              : DalmColors.textInk,
          side: BorderSide(
            color: isSelected ? DalmColors.primaryAction : DalmColors.textWarm,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          shape: const StadiumBorder(),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(
          '안 읽은 알림만',
          style: DalmTypography.caption.copyWith(
            color: isSelected ? DalmColors.textInverse : DalmColors.textInk,
          ),
        ),
      ),
    );
  }
}

class _NotificationItem extends StatelessWidget {
  const _NotificationItem({
    required this.notification,
    required this.onPressed,
  });

  final AppNotification notification;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final titleColor = notification.isRead
        ? DalmColors.textWarm
        : DalmColors.textPrimary;
    final detailColor = notification.isRead
        ? DalmColors.textDisabled
        : DalmColors.textWarm;

    return InkWell(
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 8,
              child: Padding(
                padding: const EdgeInsets.only(top: 7),
                child: notification.isRead
                    ? const SizedBox.shrink()
                    : const DecoratedBox(
                        decoration: BoxDecoration(
                          color: DalmColors.accentAction,
                          shape: BoxShape.circle,
                        ),
                        child: SizedBox(width: 7, height: 7),
                      ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style:
                              (notification.isRead
                                      ? DalmTypography.body
                                      : DalmTypography.bodyBold)
                                  .copyWith(color: titleColor),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          _formatCreatedAt(notification.createdAt),
                          style: DalmTypography.caption.copyWith(
                            fontSize: 11,
                            color: notification.isRead
                                ? DalmColors.textDisabled
                                : DalmColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    notification.message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: DalmTypography.caption.copyWith(
                      fontSize: 13,
                      color: detailColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatCreatedAt(DateTime createdAt) {
    final difference = DateTime.now().difference(createdAt.toLocal());

    if (difference.isNegative || difference.inMinutes < 1) return '방금 전';
    if (difference.inHours < 1) return '${difference.inMinutes}분 전';
    if (difference.inDays < 1) return '${difference.inHours}시간 전';
    if (difference.inDays == 1) return '어제';

    final local = createdAt.toLocal();
    return '${local.month}월 ${local.day}일';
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
  const _EmptyNotificationView({required this.unreadOnly});

  final bool unreadOnly;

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
              unreadOnly ? '읽지 않은 알림이 없어요.' : '아직 도착한 알림이 없어요.',
              style: DalmTypography.body.copyWith(
                color: DalmColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
