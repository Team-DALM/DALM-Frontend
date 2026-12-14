import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/features/photo/presentation/states/photo_rejection_reason_style.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// 확인하기 어려웠던 부분을 선으로 나눈 한 줄로 보여 준다.
class PhotoRejectionReasons extends StatelessWidget {
  const PhotoRejectionReasons({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final reason = PhotoRejectionReasonStyle.fromCode(code);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 1, color: DalmColors.border),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    context.l10n.photoRejectionReasonsLabel,
                    style: DalmTypography.body.copyWith(
                      color: DalmColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Flexible(
                  child: Text(
                    reason.labelFor(context.l10n),
                    textAlign: TextAlign.end,
                    style: DalmTypography.bodyBold.copyWith(
                      color: DalmColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const Divider(height: 1, color: DalmColors.border),
      ],
    );
  }
}
