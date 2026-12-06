import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/features/profile/presentation/widgets/shared/profile_skeleton_bar.dart';
import 'package:flutter/material.dart';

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
    return Row(
      children: [
        Expanded(
          child: _StatItem(
            value: _formatValue(photoCount),
            label: '기록한 장면',
            isLoading: isLoading,
          ),
        ),
        const _StatDivider(),
        Expanded(
          child: _StatItem(
            value: _formatValue(matchCount),
            label: '발견한 순간',
            isLoading: isLoading,
          ),
        ),
        const _StatDivider(),
        Expanded(
          child: _StatItem(
            value: _formatValue(receivedPostcardCount),
            label: '엽서',
            isLoading: isLoading,
          ),
        ),
      ],
    );
  }

  String _formatValue(int? value) => value?.toString() ?? '—';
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
      children: [
        if (isLoading)
          const ProfileSkeletonBar(width: 24, height: 19)
        else
          Text(
            value,
            style: DalmTypography.serifHeadline.copyWith(
              color: DalmColors.textPrimary,
              fontSize: 19,
              height: 1.1,
            ),
          ),
        const SizedBox(height: 5),
        Text(
          label,
          style: DalmTypography.caption.copyWith(
            color: DalmColors.textSecondary,
            fontSize: 9,
          ),
        ),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 36,
      child: VerticalDivider(width: 1, thickness: 1, color: DalmColors.border),
    );
  }
}
