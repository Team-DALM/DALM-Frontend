import 'package:flutter/material.dart';

import '../../app/theme/dalm_colors.dart';
import '../../app/theme/dalm_typography.dart';
import '../../app/theme/dalm_radius.dart';
import '../../l10n/l10n.dart';

/// 확인 창의 공통 틀.
///
/// 나 탭 안쪽 화면과 같은 모양이다: 화면 바탕과 같은 색, 제목은 왼쪽,
/// 아이콘 동그라미나 회색 상자 없이 글과 줄만 쓴다.
class DalmDialogFrame extends StatelessWidget {
  const DalmDialogFrame({
    super.key,
    required this.title,
    required this.actions,
    this.titleColor = DalmColors.textPrimary,
    this.leading,
    this.message,
    this.children = const [],
  });

  final String title;
  final Color titleColor;

  /// 제목 왼쪽에 두는 작은 그림(예: 지울 사진).
  final Widget? leading;

  /// 제목 아래 설명.
  final String? message;

  /// 설명과 버튼 사이에 두는 내용.
  final List<Widget> children;

  /// 아래에 세로로 쌓는 버튼.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final titleText = Text(
      title,
      style: DalmTypography.title.copyWith(
        fontSize: 18,
        height: 1.35,
        color: titleColor,
      ),
    );

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      backgroundColor: DalmColors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (leading == null)
              titleText
            else
              Row(
                children: [
                  leading!,
                  const SizedBox(width: 12),
                  Expanded(child: titleText),
                ],
              ),
            if (message != null) ...[
              SizedBox(height: leading == null ? 8 : 14),
              Text(
                message!,
                style: DalmTypography.caption.copyWith(
                  height: 1.45,
                  color: DalmColors.textSecondary,
                ),
              ),
            ],
            ...children,
            const SizedBox(height: 20),
            for (final (index, action) in actions.indexed) ...[
              if (index > 0) const SizedBox(height: 8),
              action,
            ],
          ],
        ),
      ),
    );
  }
}

/// 아래 줄로 나눈 안내 줄 묶음.
class DalmDialogNotes extends StatelessWidget {
  const DalmDialogNotes(this.notes, {super.key});

  final List<String> notes;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Divider(height: 1, color: DalmColors.border),
          for (final note in notes)
            DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: DalmColors.border)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(
                  note,
                  style: DalmTypography.body.copyWith(
                    height: 1.45,
                    color: DalmColors.textPrimary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

enum DalmDialogButtonVariant { primary, destructive, secondary }

/// 확인 창의 버튼. 화면 아래 큰 버튼보다 조금 낮다(48).
class DalmDialogButton extends StatelessWidget {
  const DalmDialogButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = DalmDialogButtonVariant.primary,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final DalmDialogButtonVariant variant;

  /// `true`이면 로딩 표시를 보여 주고 누르지 못하게 한다.
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final secondary = variant == DalmDialogButtonVariant.secondary;
    final background = switch (variant) {
      DalmDialogButtonVariant.primary => DalmColors.primaryAction,
      DalmDialogButtonVariant.destructive => DalmColors.destructive,
      DalmDialogButtonVariant.secondary => Colors.transparent,
    };
    final foreground = secondary
        ? DalmColors.textPrimary
        : DalmColors.textInverse;

    return SizedBox(
      height: 48,
      child: FilledButton(
        onPressed: isLoading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          // 로딩 중에는 누르지 못하게만 하고 색은 그대로 둔다.
          disabledBackgroundColor: isLoading || secondary
              ? background
              : DalmColors.surfaceMuted,
          disabledForegroundColor: isLoading
              ? foreground
              : DalmColors.textDisabled,
          elevation: 0,
          textStyle: DalmTypography.button,
          shape: RoundedRectangleBorder(
            borderRadius: DalmRadius.button,
            side: secondary
                ? const BorderSide(color: DalmColors.warmBorder)
                : BorderSide.none,
          ),
        ),
        child: isLoading
            ? SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(
                  color: foreground,
                  strokeWidth: 2,
                  semanticsLabel: context.l10n.coreLoading,
                ),
              )
            : Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}
