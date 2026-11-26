import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:flutter/material.dart';

class ReportDescriptionField extends StatelessWidget {
  const ReportDescriptionField({
    super.key,
    required this.controller,
    this.maxLength = 300,
  });

  final TextEditingController controller;
  final int maxLength;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLength: maxLength,
      minLines: 2,
      maxLines: 4,
      style: DalmTypography.body.copyWith(
        fontSize: 12,
        color: DalmColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: '추가 설명을 입력할 수 있어요. (선택)',
        hintStyle: DalmTypography.caption.copyWith(
          fontSize: 10,
          color: DalmColors.textDisabled,
        ),
        counterText: '',
        filled: true,
        fillColor: DalmColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 17,
        ),
        enabledBorder: _border,
        focusedBorder: _border.copyWith(
          borderSide: const BorderSide(color: DalmColors.warmBorder),
        ),
      ),
    );
  }

  static final _border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: BorderSide.none,
  );
}
