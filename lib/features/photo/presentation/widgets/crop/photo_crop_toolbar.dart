import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

/// 사진 크롭 화면의 초기화, 4:5 비율, 회전 도구
class PhotoCropToolbar extends StatelessWidget {
  const PhotoCropToolbar({
    super.key,
    required this.onReset,
    required this.onRotate,
  });

  final VoidCallback onReset;
  final VoidCallback onRotate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _CropToolButton(
          icon: CupertinoIcons.arrow_counterclockwise,
          label: l10n.photoCropReset,
          tooltip: l10n.photoCropResetTooltip,
          onPressed: onReset,
        ),
        const _AspectRatioIndicator(),
        _CropToolButton(
          icon: CupertinoIcons.rotate_right,
          label: l10n.photoCropRotate,
          tooltip: l10n.photoCropRotateTooltip,
          onPressed: onRotate,
        ),
      ],
    );
  }
}

/// 크롭 기능 하나를 실행하는 아이콘 버튼
class _CropToolButton extends StatelessWidget {
  const _CropToolButton({
    required this.icon,
    required this.label,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: InkResponse(
        onTap: onPressed,
        radius: 32,
        highlightColor: DalmColors.textInverse.withValues(alpha: .12),
        child: SizedBox(
          width: 72,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: DalmColors.textInverse, size: 26),
              const SizedBox(height: 9),
              Text(
                label,
                style: DalmTypography.caption.copyWith(
                  color: DalmColors.photoEditorTextSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 고정된 4:5 크롭 비율 표시
class _AspectRatioIndicator extends StatelessWidget {
  const _AspectRatioIndicator();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 42,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: DalmColors.photoEditorSurface,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '4 : 5',
              style: DalmTypography.caption.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: DalmColors.emotionalAccent,
              ),
            ),
          ),
          const SizedBox(height: 9),
          Text(
            context.l10n.photoCropFixedRatio,
            style: DalmTypography.caption.copyWith(
              color: DalmColors.photoEditorTextSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
