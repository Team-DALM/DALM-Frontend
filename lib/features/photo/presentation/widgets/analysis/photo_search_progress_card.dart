import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_word_text.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

class PhotoSearchProgressCard extends StatelessWidget {
  const PhotoSearchProgressCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const searchDays = _SearchTimeline._stepCount;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        color: DalmColors.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.photoSearchStartTitle, style: DalmTypography.bodyBold),
              Text(
                l10n.photoSearchDayProgress(1, searchDays),
                style: DalmTypography.caption.copyWith(
                  fontSize: 9,
                  color: DalmColors.secondaryAction,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const _SearchTimeline(),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.commonToday,
                style: DalmTypography.caption.copyWith(
                  fontSize: 9,
                  color: DalmColors.destructive,
                ),
              ),
              Text(
                l10n.photoSearchDaysLater(searchDays),
                style: DalmTypography.caption.copyWith(
                  fontSize: 9,
                  color: DalmColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          DalmWordText(
            l10n.photoSearchCompareNote(searchDays),
            style: DalmTypography.caption.copyWith(
              fontSize: 9,
              color: DalmColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchTimeline extends StatelessWidget {
  const _SearchTimeline();

  static const _stepCount = 7;
  static const _todayDotSize = 11.0;

  @override
  Widget build(BuildContext context) {
    final track = Row(
      children: List.generate(_stepCount * 2 - 1, (index) {
        if (index.isOdd) {
          return Expanded(
            child: Container(height: 1, color: DalmColors.border),
          );
        }

        final isToday = index == 0;
        return Container(
          width: isToday ? _todayDotSize : 6,
          height: isToday ? _todayDotSize : 6,
          decoration: BoxDecoration(
            color: isToday ? DalmColors.emotionalAccent : DalmColors.border,
            shape: BoxShape.circle,
          ),
        );
      }),
    );

    if (MediaQuery.disableAnimationsOf(context)) return track;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeOutCubic,
      child: track,
      builder: (context, reveal, child) {
        return ClipRect(clipper: _TimelineReveal(reveal), child: child);
      },
    );
  }
}

class _TimelineReveal extends CustomClipper<Rect> {
  const _TimelineReveal(this.reveal);

  final double reveal;

  @override
  Rect getClip(Size size) {
    final firstDotWidth = _SearchTimeline._todayDotSize.clamp(0, size.width);
    final width = firstDotWidth + (size.width - firstDotWidth) * reveal;
    return Rect.fromLTWH(0, 0, width, size.height);
  }

  @override
  bool shouldReclip(_TimelineReveal oldClipper) => reveal != oldClipper.reveal;
}
