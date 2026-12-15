import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/features/profile/presentation/widgets/shared/profile_skeleton_bar.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// 지금까지의 기록 수. 위아래 줄 사이에 같은 폭의 세 칸으로 나눠 가운데 맞춰 보여 준다.
class ProfileStats extends StatelessWidget {
  const ProfileStats({
    super.key,
    this.photoCount,
    this.matchCount,
    this.receivedPostcardCount,
    this.isLoading = false,
  });

  final int? photoCount;
  final int? matchCount;
  final int? receivedPostcardCount;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = [
      (photoCount, l10n.profileStatsRecordedScenes),
      (matchCount, l10n.profileStatsFoundMoments),
      (receivedPostcardCount, l10n.profileStatsReceivedPostcards),
    ];
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border.symmetric(
          horizontal: BorderSide(color: DalmColors.border),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: IntrinsicHeight(
          child: Row(
            children: [
              for (final (index, (value, label)) in items.indexed) ...[
                if (index > 0)
                  const VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: DalmColors.border,
                  ),
                Expanded(
                  child: _StatItem(
                    value: value?.toString() ?? '—',
                    label: label,
                    isLoading: isLoading,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.value,
    required this.label,
    required this.isLoading,
  });

  final String value;
  final String label;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
            child: ProfileSkeletonBar(width: 28, height: 18),
          )
        else
          Text(
            value,
            textAlign: TextAlign.center,
            style: DalmTypography.title.copyWith(
              color: DalmColors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: DalmTypography.caption.copyWith(
            color: DalmColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
