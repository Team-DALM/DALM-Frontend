import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../app/theme/dalm_colors.dart';
import '../../app/theme/dalm_line.dart';
import '../../app/theme/dalm_typography.dart';
import '../../l10n/l10n.dart';
import 'dalm_word_text.dart';

/// 아래에서 올라오는 창을 같은 모양으로 연다.
///
/// 화면 바탕과 같은 색, 위쪽 모서리만 둥글게, 뒤는 같은 어둡기로 가린다.
///
/// 여닫는 움직임은 아이폰 창처럼 빠르게 나와 부드럽게 멈춘다.
Future<T?> showDalmSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool useRootNavigator = false,
}) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: useRootNavigator,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: false,
    backgroundColor: DalmColors.background,
    barrierColor: DalmColors.overlay,
    clipBehavior: Clip.antiAlias,
    sheetAnimationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 360),
      reverseDuration: Duration(milliseconds: 260),
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: builder,
  );
}

/// 아래에서 올라오는 창의 공통 틀.
///
/// 확인 창([DalmDialogFrame])과 같은 모양이다: 제목은 왼쪽,
/// 색 상자 없이 글과 줄만 쓴다.
class DalmSheetFrame extends StatelessWidget {
  const DalmSheetFrame({
    super.key,
    required this.title,
    required this.children,
    this.message,
    this.onClose,
  });

  final String title;

  /// 제목 아래 설명.
  final String? message;

  /// 있으면 제목 오른쪽에 닫기 버튼을 둔다.
  final VoidCallback? onClose;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final titleText = DalmWordText(
      title,
      style: DalmTypography.title.copyWith(
        fontSize: 18,
        height: 1.35,
        color: DalmColors.textPrimary,
      ),
    );

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: DalmColors.warmBorder,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            SizedBox(height: onClose == null ? 22 : 10),
            if (onClose == null)
              titleText
            else
              Row(
                children: [
                  Expanded(child: titleText),
                  IconButton(
                    tooltip: context.l10n.commonClose,
                    onPressed: onClose,
                    icon: const Icon(CupertinoIcons.xmark, size: 18),
                    color: DalmColors.textPrimary,
                  ),
                ],
              ),
            if (message != null) ...[
              const SizedBox(height: 8),
              DalmWordText(
                message!,
                style: DalmTypography.caption.copyWith(
                  height: 1.45,
                  color: DalmColors.textSecondary,
                ),
              ),
            ],
            ...children,
          ],
        ),
      ),
    );
  }
}

/// 아래 줄로 나눈 창 안의 줄. 제목과 한 줄 설명, 오른쪽 끝에 표시 하나.
class DalmSheetRow extends StatelessWidget {
  const DalmSheetRow({
    super.key,
    required this.title,
    this.description,
    this.titleColor = DalmColors.textPrimary,
    this.onTap,
    this.trailing = const Icon(
      CupertinoIcons.chevron_right,
      size: 15,
      color: DalmColors.textSecondary,
    ),
  });

  final String title;
  final String? description;
  final Color titleColor;
  final VoidCallback? onTap;

  /// 오른쪽 끝에 두는 것. `null`이면 아무것도 두지 않는다.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: const BoxDecoration(border: DalmLine.bottom),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: DalmTypography.body.copyWith(
                        fontSize: 15,
                        color: titleColor,
                      ),
                    ),
                    if (description != null) ...[
                      const SizedBox(height: 4),
                      DalmWordText(
                        description!,
                        style: DalmTypography.caption.copyWith(
                          height: 1.45,
                          color: DalmColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 12), trailing!],
            ],
          ),
        ),
      ),
    );
  }
}
