import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:flutter/material.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  // TODO: API 연결 후 ViewModel의 AsyncValue.loading 상태로 교체한다.
  var _isLoading = false;
  var _showUnreadOnly = false;
  var _notifications = _previewNotifications;

  int get _unreadCount =>
      _notifications.where((notification) => !notification.isRead).length;

  List<_NotificationPreviewData> get _visibleNotifications {
    if (!_showUnreadOnly) return _notifications;
    return _notifications
        .where((notification) => !notification.isRead)
        .toList();
  }

  void _readAll() {
    if (_unreadCount == 0) return;
    setState(() {
      _notifications = _notifications
          .map((notification) => notification.copyWith(isRead: true))
          .toList();
    });
  }

  void _toggleUnreadOnly() {
    setState(() => _showUnreadOnly = !_showUnreadOnly);
  }

  @override
  Widget build(BuildContext context) {
    final visibleNotifications = _visibleNotifications;

    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: '알림',
        showBackButton: true,
        leadingWidth: 44,
        actionLabel: '모두 읽음',
        onActionPressed: _readAll,
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            _NotificationToolbar(
              isLoading: _isLoading,
              unreadCount: _unreadCount,
              showUnreadOnly: _showUnreadOnly,
              onFilterPressed: _toggleUnreadOnly,
            ),
            Expanded(
              child: _isLoading
                  ? const _NotificationSkeletonList()
                  : visibleNotifications.isEmpty
                  ? _EmptyNotificationView(unreadOnly: _showUnreadOnly)
                  : ListView.separated(
                      padding: EdgeInsets.zero,
                      itemCount: visibleNotifications.length,
                      separatorBuilder: (context, index) => const Divider(
                        height: 1,
                        thickness: 1,
                        indent: 38,
                        endIndent: 20,
                        color: DalmColors.border,
                      ),
                      itemBuilder: (context, index) => _NotificationItem(
                        notification: visibleNotifications[index],
                      ),
                    ),
            ),
          ],
        ),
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
    _opacity = Tween<double>(begin: 0.35, end: 0.75).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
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
  const _NotificationItem({required this.notification});

  final _NotificationPreviewData notification;

  @override
  Widget build(BuildContext context) {
    final titleColor = notification.isRead
        ? DalmColors.textWarm
        : DalmColors.textPrimary;
    final detailColor = notification.isRead
        ? DalmColors.textDisabled
        : DalmColors.textWarm;

    return InkWell(
      onTap: () {
        // TODO: API 연결 후 읽음 처리와 target 화면 이동을 연결한다.
      },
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
                          notification.timeLabel,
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

final class _NotificationPreviewData {
  const _NotificationPreviewData({
    required this.title,
    required this.message,
    required this.timeLabel,
    required this.isRead,
  });

  final String title;
  final String message;
  final String timeLabel;
  final bool isRead;

  _NotificationPreviewData copyWith({bool? isRead}) {
    return _NotificationPreviewData(
      title: title,
      message: message,
      timeLabel: timeLabel,
      isRead: isRead ?? this.isRead,
    );
  }
}

const _previewNotifications = [
  _NotificationPreviewData(
    title: '새로운 닮은 순간을 발견했어요',
    message: '서로 닮은 두 순간이 연결되었어요.',
    timeLabel: '방금 전',
    isRead: false,
  ),
  _NotificationPreviewData(
    title: '새 엽서가 도착했어요',
    message: '당신의 순간에 따뜻한 답장이 도착했어요.',
    timeLabel: '12분 전',
    isRead: false,
  ),
  _NotificationPreviewData(
    title: '사진 검증이 완료됐어요',
    message: '오늘의 사진이 정상적으로 등록되었어요.',
    timeLabel: '1시간 전',
    isRead: false,
  ),
  _NotificationPreviewData(
    title: '탐색이 종료되었어요',
    message: '이번에는 닮은 순간을 찾지 못했어요.',
    timeLabel: '어제',
    isRead: true,
  ),
];
