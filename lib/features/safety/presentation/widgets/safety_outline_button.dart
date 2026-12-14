import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:flutter/material.dart';
import 'package:dalm/app/theme/dalm_radius.dart';

/// 줄 오른쪽에 두는 작은 테두리 버튼("다시 표시", "차단 해제").
class SafetyOutlineButton extends StatelessWidget {
  const SafetyOutlineButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: DalmColors.textPrimary,
        minimumSize: const Size(0, 36),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        side: const BorderSide(color: DalmColors.warmBorder),
        shape: DalmRadius.smallShape,
        textStyle: DalmTypography.caption.copyWith(fontWeight: FontWeight.w600),
      ),
      child: Text(label),
    );
  }
}
