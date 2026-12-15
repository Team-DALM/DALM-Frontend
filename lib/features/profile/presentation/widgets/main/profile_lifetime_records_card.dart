import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:flutter/material.dart';
import 'package:dalm/app/theme/dalm_radius.dart';
import 'package:dalm/l10n/l10n.dart';

class ProfileLifetimeRecordsCard extends StatelessWidget {
  const ProfileLifetimeRecordsCard({
    super.key,
    required this.photoCount,
    required this.onViewAll,
  });

  final int? photoCount;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final countText = photoCount == null
        ? l10n.profileLifetimeLoading
        : l10n.profileLifetimeCount(photoCount!);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 15, 13, 15),
      decoration: BoxDecoration(
        color: DalmColors.profileRecordSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: DalmColors.profileRecordBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D11141B),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.profileLifetimeTitle,
                  style: DalmTypography.bodyBold.copyWith(
                    color: DalmColors.textPrimary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  countText,
                  style: DalmTypography.caption.copyWith(
                    color: DalmColors.textSecondary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton(
            key: const Key('view-all-moments-button'),
            onPressed: onViewAll,
            style: OutlinedButton.styleFrom(
              foregroundColor: DalmColors.secondaryAction,
              side: const BorderSide(color: DalmColors.secondaryAction),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: DalmRadius.smallShape,
            ),
            child: Text(
              l10n.profileLifetimeViewMoments,
              style: DalmTypography.caption.copyWith(fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }
}
