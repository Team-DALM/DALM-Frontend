import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_profile_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:flutter/material.dart';

class ProfileVisionPendingCard extends StatelessWidget {
  const ProfileVisionPendingCard({super.key, required this.monthLabel});

  final String monthLabel;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            DalmProfileColors.cardStart,
            DalmProfileColors.cardMiddle,
            DalmProfileColors.cardEnd,
          ],
          stops: [0, 0.66, 1],
        ),
      ),
      child: SizedBox(
        height: 180,
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$monthLabel · YOUR VISION',
                style: DalmTypography.caption.copyWith(
                  color: DalmProfileColors.cardMuted,
                  fontSize: 8,
                ),
              ),
              const Spacer(),
              Center(
                child: Column(
                  children: [
                    const Icon(
                      Icons.photo_camera_outlined,
                      color: DalmProfileColors.cardMuted,
                      size: 36,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      '기록이 쌓이면 나의 시선을 분석해드려요.',
                      textAlign: TextAlign.center,
                      style: DalmTypography.serifBody.copyWith(
                        color: DalmColors.textInverse,
                        fontSize: 16,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '3개의 순간부터 나만의 시선을 분석해드려요.',
                  style: DalmTypography.caption.copyWith(
                    color: DalmProfileColors.cardMuted,
                    fontSize: 8,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
