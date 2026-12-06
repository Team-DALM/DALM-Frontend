import 'package:flutter/material.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';

class MomentPhotoDateBadge extends StatelessWidget {
  const MomentPhotoDateBadge({
    super.key,
    required this.date,
    this.singleLine = false,
  });

  final DateTime date;
  final bool singleLine;

  @override
  Widget build(BuildContext context) {
    const months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: DalmColors.primaryAction.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              '${months[local.month - 1]} $day ·${singleLine ? ' ' : '\n'}$hour:$minute',
              textAlign: TextAlign.center,
              style: DalmTypography.caption.copyWith(
                fontSize: 10,
                color: DalmColors.textInverse,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
