import 'package:dalm/l10n/l10n.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:flutter/material.dart';

/// 추가 설명 입력칸. 상자 없이 아래 줄만 둔다.
class ReportDescriptionField extends StatelessWidget {
  const ReportDescriptionField({
    super.key,
    required this.controller,
    this.maxLength = 1000,
  });

  final TextEditingController controller;
  final int maxLength;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLength: maxLength,
      minLines: 1,
      maxLines: 3,
      style: DalmTypography.body.copyWith(
        fontSize: 15,
        color: DalmColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: context.l10n.safetyReportDescriptionHint,
        hintStyle: DalmTypography.body.copyWith(
          fontSize: 15,
          color: DalmColors.textDisabled,
        ),
        counterText: '',
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: DalmColors.border),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: DalmColors.textPrimary),
        ),
      ),
    );
  }
}
