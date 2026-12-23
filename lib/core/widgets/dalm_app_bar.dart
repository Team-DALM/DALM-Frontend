import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/app_routes.dart';
import '../../app/theme/dalm_colors.dart';
import '../../app/theme/dalm_line.dart';
import '../../app/theme/dalm_typography.dart';
import '../../l10n/l10n.dart';

/// 화면 위쪽 제목 줄. 제목은 가운데에 두고, 아래 선은 내용이 이 줄 밑으로
/// 지나갈 때만 보인다.
class DalmAppBar extends StatefulWidget implements PreferredSizeWidget {
  const DalmAppBar({
    super.key,
    required this.title,
    this.showBackButton = false,
    this.onBackPressed,
    this.actionLabel,
    this.onActionPressed,
    this.infoLabel,
    this.onNotificationPressed,
    this.hasUnreadNotification = false,
    this.onMorePressed,
    this.onDark = false,
    this.backgroundColor,
    this.showLineWhenScrolled = true,
  }) : assert(
         actionLabel == null || onActionPressed != null,
         'actionLabel을 사용하려면 onActionPressed도 전달해야 합니다.',
       ),
       assert(
         (actionLabel == null || infoLabel == null) &&
             (actionLabel == null || onNotificationPressed == null) &&
             (actionLabel == null || onMorePressed == null) &&
             (infoLabel == null || onMorePressed == null),
         '오른쪽 액션은 정보 문구, 알림, 더보기 버튼과 동시에 사용할 수 없습니다.',
       );

  final String title;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final String? actionLabel;
  final VoidCallback? onActionPressed;
  final String? infoLabel;
  final VoidCallback? onNotificationPressed;
  final bool hasUnreadNotification;
  final VoidCallback? onMorePressed;

  /// 사진이나 먹색 바탕 위에 얹을 때: 바탕 없이 흰 글씨·아이콘, 아래 선 없음.
  final bool onDark;

  /// 바탕색을 따로 정할 때만 준다. 없으면 [onDark]에 따라 투명 또는 기본 바탕.
  final Color? backgroundColor;

  /// 제목 아래에 따로 고정된 줄(탭 등)이 있어 내용이 그 밑으로 지나가면 끈다.
  final bool showLineWhenScrolled;

  /// 밝은 바탕의 상태 표시줄. 바탕이 투명하면 [AppBar]가 어두운 바탕으로 보고
  /// 흰 글씨를 쓰므로 직접 정한다. 아래쪽 이동 막대는 건드리지 않는다.
  static const _darkStatusBar = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  );

  static final titleStyle = DalmTypography.title.copyWith(
    fontSize: 17,
    fontWeight: FontWeight.w600,
  );

  /// 돌아갈 화면이 없으면(알림 등으로 바로 연 화면) 홈으로 보낸다.
  /// 그래야 뒤로가기 아이콘이 아무 반응 없이 멈추지 않는다.
  static void _goBack(BuildContext context) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.maybePop();
      return;
    }
    GoRouter.maybeOf(context)?.go(AppRoutes.home);
  }

  /// 글씨를 크게 키워도 오른쪽 행동이 뒤로 가기를 덮지 않게 한다.
  static Widget _action(BuildContext context, Widget button) =>
      MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.34,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width / 2,
          ),
          child: button,
        ),
      );

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  State<DalmAppBar> createState() => _DalmAppBarState();
}

class _DalmAppBarState extends State<DalmAppBar> {
  ScrollNotificationObserverState? _scroll;
  bool _scrolledUnder = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scroll?.removeListener(_onScroll);
    _scroll = ScrollNotificationObserver.maybeOf(context)
      ?..addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll?.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll(ScrollNotification notification) {
    if (notification is! ScrollUpdateNotification ||
        notification.depth != 0 ||
        notification.metrics.axis != Axis.vertical) {
      return;
    }
    final under = notification.metrics.extentBefore > 0;
    if (under != _scrolledUnder) setState(() => _scrolledUnder = under);
  }

  @override
  Widget build(BuildContext context) {
    final onDark = widget.onDark;
    final onMorePressed = widget.onMorePressed;
    final onNotificationPressed = widget.onNotificationPressed;
    final foreground = onDark ? DalmColors.textInverse : DalmColors.textPrimary;
    // 바탕 없이 얹은 앱 바도 내용이 밑으로 지나가면 바탕을 깔아 글이 겹치지 않게 한다.
    final needsCover =
        _scrolledUnder &&
        !onDark &&
        widget.backgroundColor == Colors.transparent;
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: needsCover
          ? DalmColors.background
          : widget.backgroundColor ??
                (onDark ? Colors.transparent : DalmColors.background),
      foregroundColor: foreground,
      systemOverlayStyle: onDark
          ? SystemUiOverlayStyle.light
          : DalmAppBar._darkStatusBar,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      shape: _scrolledUnder && !onDark && widget.showLineWhenScrolled
          ? DalmLine.bottom
          : null,
      leading: widget.showBackButton
          ? IconButton(
              onPressed:
                  widget.onBackPressed ?? () => DalmAppBar._goBack(context),
              icon: const Icon(CupertinoIcons.chevron_back),
              tooltip: context.l10n.commonBack,
            )
          : null,
      titleSpacing: widget.showBackButton ? 0 : 16,

      title: Text(
        widget.title,
        style: DalmAppBar.titleStyle.copyWith(color: foreground),
      ),

      actions: [
        if (widget.actionLabel case final actionLabel?)
          DalmAppBar._action(
            context,
            TextButton(
              onPressed: widget.onActionPressed,
              style: TextButton.styleFrom(
                foregroundColor: DalmColors.textSecondary,
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: Text(
                actionLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: onDark
                    ? DalmTypography.body.copyWith(
                        fontWeight: FontWeight.w600,
                        color: foreground,
                      )
                    : DalmTypography.caption.copyWith(
                        color: DalmColors.textSecondary,
                      ),
              ),
            ),
          )
        else if (widget.infoLabel case final infoLabel?)
          Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: onNotificationPressed == null ? 16 : 4,
            ),
            child: Center(
              child: Text(
                infoLabel,
                style: DalmTypography.caption.copyWith(
                  color: DalmColors.textSecondary,
                ),
              ),
            ),
          )
        else if (onMorePressed != null)
          IconButton(
            onPressed: onMorePressed,
            icon: Icon(
              CupertinoIcons.ellipsis,
              size: 22,
              color: onDark ? DalmColors.textInverse : DalmColors.textSecondary,
            ),
            tooltip: context.l10n.commonMore,
          ),
        if (onNotificationPressed != null)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              onPressed: onNotificationPressed,
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(
                    CupertinoIcons.bell,
                    size: 23,
                    color: DalmColors.textPrimary,
                  ),
                  if (widget.hasUnreadNotification)
                    const Positioned(
                      top: 1,
                      right: 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: DalmColors.accentAction,
                          shape: BoxShape.circle,
                        ),
                        child: SizedBox(width: 8, height: 8),
                      ),
                    ),
                ],
              ),
              tooltip: context.l10n.coreAppBarNotifications,
            ),
          ),
      ],
    );
  }
}
