import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_profile_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_analysis_card.dart';
import 'package:flutter/material.dart';

class ProfileTimeCard extends StatelessWidget {
  const ProfileTimeCard({super.key, required this.hour});

  final int? hour;

  @override
  Widget build(BuildContext context) {
    return ProfileAnalysisCard(
      title: '자주 머문 시간',
      child: Column(
        children: [
          Align(
            alignment: const Alignment(0.55, 0),
            child: Text(
              hour == null
                  ? '기록 없음'
                  : '${hour!.toString().padLeft(2, '0')}:00–${((hour! + 1) % 24).toString().padLeft(2, '0')}:00',
              style: DalmTypography.caption.copyWith(
                color: DalmColors.secondaryAction,
                fontSize: 9,
              ),
            ),
          ),
          const SizedBox(height: 9),
          _TimeRangeBar(hour: hour),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '00:00',
                style: DalmTypography.caption.copyWith(
                  color: DalmColors.textWarm,
                  fontSize: 9,
                ),
              ),
              Text(
                '24:00',
                style: DalmTypography.caption.copyWith(
                  color: DalmColors.textWarm,
                  fontSize: 9,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimeRangeBar extends StatelessWidget {
  const _TimeRangeBar({required this.hour});

  final int? hour;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 14,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: 6,
            decoration: BoxDecoration(
              color: DalmProfileColors.analysisTrack,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          if (hour != null) ...[
            Align(
              alignment: Alignment((hour! / 23 * 2) - 1, 0),
              child: FractionallySizedBox(
                widthFactor: 0.12,
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    color: DalmProfileColors.analysisGold,
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment((hour! / 23 * 2) - 1, 0),
              child: Container(
                width: 14,
                height: 14,
                decoration: const BoxDecoration(
                  color: DalmProfileColors.analysisGold,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
