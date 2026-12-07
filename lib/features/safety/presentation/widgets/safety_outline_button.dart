import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:flutter/material.dart';

class SafetyOutlineButton extends StatelessWidget {
  const SafetyOutlineButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.width = 80,
    this.height = 34,
  });

  final String label;
  final VoidCallback? onPressed;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: DalmColors.secondaryAction,
          padding: EdgeInsets.zero,
          side: const BorderSide(color: DalmColors.secondaryAction),
          shape: const StadiumBorder(),
          textStyle: DalmTypography.caption.copyWith(
            fontSize: 9,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: Text(label),
      ),
    );
  }
}
