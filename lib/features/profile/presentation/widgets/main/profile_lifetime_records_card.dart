import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:flutter/material.dart';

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
    final countText = photoCount == null
        ? '기록을 불러오고 있어요.'
        : '총 $photoCount개의 장면을 기록했어요.';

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
                  '지금까지의 기록',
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
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              '순간들 보러가기',
              style: DalmTypography.caption.copyWith(fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }
}
