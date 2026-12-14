import 'package:dalm/core/widgets/dalm_refresh.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/core/widgets/authenticated_network_image_provider.dart';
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
        // 선은 제목 줄 대신 전체 · 안 읽음 탭 아래에 긋는다.
        dividerColor: Colors.transparent,
        // 안 읽은 알림이 있을 때만 보인다. 없을 때 누를 수 없는 같은 글자를 두지 않는다.
        actionLabel: (data?.unreadCount ?? 0) > 0 ? '모두 읽음' : null,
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
    return DalmRefresh(
      onRefresh: onRefresh,
      child: ListView.builder(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: notifications.length + (isLoadingMore ? 1 : 0),
        findChildIndexCallback: (key) => rowIndices[key],
        itemBuilder: (context, index) {
          if (index == notifications.length) return const _LoadMoreIndicator();

          final notification = notifications[index];
          return _NotificationItem(
            key: ValueKey(notification.id),
            notification: notification,
            timestamp: _formatTime(notification.createdAt.toLocal(), now),
            onPressed: () => onNotificationPressed(notification),
            onDelete: () => onNotificationDeleted(notification),
          );
        },
      ),
    );
  }

  /// 날짜 묶음 제목 없이 줄마다 '12분 전', '어제 11:25', '12월 10일 13:25'처럼 적는다.
  String _formatTime(DateTime date, DateTime now) {
    if (DateUtils.isSameDay(date, now)) {
      final elapsed = now.difference(date);
      if (elapsed.inMinutes < 1) return '방금 전';
      if (elapsed.inHours < 1) return '${elapsed.inMinutes}분 전';
      return '${elapsed.inHours}시간 전';
    }
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    final time = '$hour:$minute';
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    if (DateUtils.isSameDay(date, yesterday)) return '어제 $time';
    final monthDay = '${date.month}월 ${date.day}일';
    return date.year == now.year
        ? '$monthDay $time'
        : '${date.year}년 $monthDay $time';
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
    return DalmRefresh(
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
      padding: const EdgeInsets.only(top: 16),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      separatorBuilder: (context, index) => const Divider(
        height: 1,
        thickness: 1,
        indent: 20,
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
        padding: EdgeInsets.fromLTRB(20, 16, 20, 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SkeletonBlock(width: 48, height: 11),
                  SizedBox(height: 8),
                  _SkeletonBlock(width: 170, height: 15),
                  SizedBox(height: 8),
                  _SkeletonBlock(width: 220, height: 12),
                ],
              ),
            ),
            SizedBox(width: 14),
            _SkeletonBlock(width: 72, height: 72),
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
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(20, 4, 20, 0),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: DalmColors.border)),
    ),
    child: Row(
      children: [
        _NotificationFilter(
          label: '전체',
          selected: !showUnreadOnly,
          onPressed: isLoading ? null : () => onFilterChanged(false),
        ),
        const SizedBox(width: 20),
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
    button: true,
    enabled: onPressed != null,
    child: InkWell(
      onTap: onPressed,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Center(
          widthFactor: 1,
          // 고른 쪽만 밑줄을 긋는다(숨긴 항목 화면의 탭과 같은 모양).
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: selected ? DalmColors.textPrimary : Colors.transparent,
                  width: 2,
                ),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: DalmTypography.bodyBold.copyWith(
                      fontSize: 15,
                      color: selected
                          ? DalmColors.textPrimary
                          : DalmColors.textSecondary,
                    ),
                  ),
                  if (count > 0) ...[
                    const SizedBox(width: 5),
                    Text(
                      '$count',
                      style: DalmTypography.bodyBold.copyWith(
                        fontSize: 15,
                        color: DalmColors.secondaryAction,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _NotificationItem extends StatelessWidget {
  const _NotificationItem({
    super.key,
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
    final myImage = notification.myImageUrl;
    final partnerImage = notification.partnerImageUrl;
    final hasImage = myImage != null || partnerImage != null;
    return DecoratedBox(
      // 줄 배경이 불투명해서, 아래 줄은 배경 위에 그려야 보인다.
      position: DecorationPosition.foreground,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: DalmColors.border)),
      ),
      child: ClipRect(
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
                    Text('삭제', style: TextStyle(color: DalmColors.textInverse)),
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
              color: DalmColors.background,
              child: InkWell(
                onTap: onPressed,
                child: ConstrainedBox(
                  // 사진이 붙은 줄은 사진(72)에 위아래 여백을 더한 높이로 맞춘다.
                  constraints: BoxConstraints(minHeight: hasImage ? 104 : 72),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 안 읽음 점은 날짜 글씨 앞에 둔다.
                              Row(
                                children: [
                                  if (unread) ...[
                                    Semantics(
                                      label: '읽지 않음',
                                      child: const DecoratedBox(
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: DalmColors.secondaryAction,
                                        ),
                                        child: SizedBox.square(dimension: 6),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                  ],
                                  Flexible(
                                    child: Text(
                                      timestamp,
                                      style: DalmTypography.caption.copyWith(
                                        fontSize: 12,
                                        height: 1.4,
                                        color: DalmColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                notification.title,
                                style: DalmTypography.body.copyWith(
                                  fontSize: 16,
                                  height: 1.35,
                                  color: DalmColors.textPrimary,
                                  fontWeight: unread
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                notification.message,
                                style: DalmTypography.body.copyWith(
                                  fontSize: 14,
                                  height: 1.4,
                                  color: DalmColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (hasImage) ...[
                          const SizedBox(width: 14),
                          _NotificationThumbnail(
                            myImageUrl: myImage,
                            partnerImageUrl: partnerImage,
                          ),
                        ],
                      ],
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

/// 줄 오른쪽에 붙이는 사진. 두 장이면 내 장면 위에 상대 장면을 겹치고,
/// 한 장이면 72 정사각형 하나만 둔다.
class _NotificationThumbnail extends StatelessWidget {
  const _NotificationThumbnail({
    required this.myImageUrl,
    required this.partnerImageUrl,
  });

  final String? myImageUrl;
  final String? partnerImageUrl;

  static const _size = 72.0;

  @override
  Widget build(BuildContext context) {
    final my = myImageUrl;
    final partner = partnerImageUrl;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: _size,
        child: my != null && partner != null
            ? Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    child: _Photo(url: my, size: 50, radius: 9),
                  ),
                  Positioned(
                    right: -2,
                    bottom: -2,
                    // 바탕색 테두리로 뒤 사진과 떼어 보이게 한다.
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: DalmColors.background,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: _Photo(url: partner, size: 50, radius: 9),
                    ),
                  ),
                ],
              )
            : _Photo(url: (my ?? partner)!, size: _size, radius: 10),
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.url, required this.size, required this.radius});

  final String url;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox.square(
        dimension: size,
        child: Image(
          image: AuthenticatedNetworkImageProvider(url),
          fit: BoxFit.cover,
          // 불러오는 동안이나 실패하면 옅은 바탕만 둔다.
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) =>
              frame == null && !wasSynchronouslyLoaded
              ? const ColoredBox(color: DalmColors.surfaceMuted)
              : child,
          errorBuilder: (context, error, stackTrace) =>
              const ColoredBox(color: DalmColors.surfaceMuted),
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
            Text(
              unreadOnly ? '새 알림을 모두 확인했어요.' : '아직 도착한 알림이 없어요.',
              style: DalmTypography.body.copyWith(
                fontSize: 15,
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
