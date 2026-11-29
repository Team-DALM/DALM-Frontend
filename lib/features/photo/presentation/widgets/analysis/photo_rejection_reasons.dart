import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/features/photo/presentation/states/photo_rejection_reason_style.dart';
import 'package:flutter/material.dart';

class PhotoRejectionReasons extends StatelessWidget {
  const PhotoRejectionReasons({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final chipStyle = PhotoRejectionReasonStyle.fromCode(code);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      decoration: BoxDecoration(
        color: DalmColors.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '사진에서 확인하기 어려웠던 부분',
            style: DalmTypography.caption.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: DalmColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: chipStyle.background,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              chipStyle.label,
              textAlign: TextAlign.center,
              style: DalmTypography.caption.copyWith(
                fontSize: 12,
                color: chipStyle.foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
