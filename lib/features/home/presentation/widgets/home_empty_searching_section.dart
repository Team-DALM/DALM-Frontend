import 'package:dalm/core/widgets/dalm_word_text.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_progress_indicator.dart';

class HomeEmptySearchingSection extends StatelessWidget {
  const HomeEmptySearchingSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DalmWordText(
          l10n.homeEmptySearchingTitle,
          style: DalmTypography.bodyBold.copyWith(
            color: DalmColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        DalmWordText(
          l10n.homeEmptySearchingBody,
          style: DalmTypography.caption.copyWith(
            color: DalmColors.textSecondary,
          ),
        ),
        const SizedBox(height: 24),
        const DalmProgressIndicator.daily(currentDay: 1, totalDays: 7),
      ],
    );
  }
}
