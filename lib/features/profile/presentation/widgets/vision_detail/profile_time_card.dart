import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_profile_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_analysis_card.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// 사진을 가장 많이 올린 시각을 넘김식 디지털 시계로 보여 준다.
///
/// 숫자 네 칸('16:00')을 크게 두고, 그 아래에 그 시간에 올린 장수와
/// 아침·오후·저녁·밤 네 때의 장수를 한 줄로 적는다.
class ProfileTimeCard extends StatelessWidget {
  const ProfileTimeCard({super.key, required this.hours});

  /// 시(0~23)별 등록 장수.
  final Map<int, int> hours;

  /// 때 이름은 문구의 select 값(morning·afternoon·evening·night)이다.
  static const _periods = [
    ('morning', 6, 12),
    ('afternoon', 12, 18),
    ('evening', 18, 24),
    ('night', 0, 6),
  ];

  int? get _peak {
    final entries = hours.entries.where((e) => e.value > 0);
    if (entries.isEmpty) return null;
    return entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  static String _two(int hour) => (hour % 24).toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final peak = _peak;
    if (peak == null) {
      return ProfileAnalysisCard(
        title: l10n.profileTimeTitle,
        child: Text(
          l10n.profileTimeEmpty,
          style: DalmTypography.caption.copyWith(
            color: DalmColors.textSecondary,
          ),
        ),
      );
    }
    final peakCount = hours[peak]!;
    final periods = [
      for (final (id, from, to) in _periods)
        (
          id: id,
          label: l10n.profileTimePeriodLabel(id),
          range: l10n.profileTimePeriodRange(_two(from), _two(to)),
          count: [for (var h = from; h < to; h++) hours[h] ?? 0]
              .fold(0, (a, b) => a + b),
        ),
    ];
    final most = periods.reduce((a, b) => a.count >= b.count ? a : b);
    return ProfileAnalysisCard(
      title: l10n.profileTimeTitle,
      trailing: l10n.profileTimeMostly(most.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            container: true,
            label: l10n.profileTimePeakSemantics(peak, peakCount),
            child: ExcludeSemantics(
              child: Center(child: _FlipClock(hour: peak)),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            l10n.profileTimePeakSentence(peak, (peak + 1) % 24, peakCount),
            textAlign: TextAlign.center,
            style: DalmTypography.body.copyWith(
              fontSize: 14,
              height: 1.4,
              color: DalmColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          const Divider(height: 1, color: DalmColors.border),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, period) in periods.indexed) ...[
                  if (index > 0)
                    const VerticalDivider(
                      width: 1,
                      thickness: 1,
                      indent: 18,
                      endIndent: 18,
                      color: DalmColors.border,
                    ),
                  Expanded(
                    child: _Period(
                      label: period.label,
                      range: period.range,
                      count: period.count,
                      highlighted: period.count == most.count && most.count > 0,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 숫자마다 파스텔 금색 칸 하나, 가운데에 가는 가로줄이 지나는 넘김식 시계.
class _FlipClock extends StatelessWidget {
  const _FlipClock({required this.hour});

  final int hour;

  @override
  Widget build(BuildContext context) {
    final digits = ProfileTimeCard._two(hour);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Digit(digits[0]),
        const SizedBox(width: 6),
        _Digit(digits[1]),
        const _Colon(),
        const _Digit('0'),
        const SizedBox(width: 6),
        const _Digit('0'),
      ],
    );
  }
}

class _Digit extends StatelessWidget {
  const _Digit(this.digit);

  final String digit;

  static const double width = 54;
  static const double height = 72;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: DalmProfileColors.pastelGold,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: TweenAnimationBuilder<double>(
                  // 처음 뜰 때 숫자가 위에서 살짝 내려앉는다.
                  tween: Tween(begin: 0, end: 1),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  builder: (context, t, child) => Opacity(
                    opacity: t,
                    child: Transform.translate(
                      offset: Offset(0, -10 * (1 - t)),
                      child: child,
                    ),
                  ),
                  child: Text(
                    digit,
                    textScaler: TextScaler.noScaling,
                    style: DalmTypography.title.copyWith(
                      fontSize: 44,
                      height: 1,
                      letterSpacing: 0,
                      color: DalmColors.textInk,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
            // 넘김식 시계의 이음매.
            Align(
              child: Container(
                height: 1.5,
                color: DalmColors.textInverse.withValues(alpha: .55),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Colon extends StatelessWidget {
  const _Colon();

  @override
  Widget build(BuildContext context) {
    Widget dot() => Container(
      width: 7,
      height: 7,
      decoration: const BoxDecoration(
        color: DalmProfileColors.pastelGold,
        shape: BoxShape.circle,
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 9),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [dot(), const SizedBox(height: 14), dot()],
      ),
    );
  }
}

class _Period extends StatelessWidget {
  const _Period({
    required this.label,
    required this.range,
    required this.count,
    required this.highlighted,
  });

  final String label;
  final String range;
  final int count;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 4),
      child: Column(
        children: [
          Text(
            context.l10n.profilePhotoCountCompact(count),
            textAlign: TextAlign.center,
            style: DalmTypography.title.copyWith(
              fontSize: 17,
              height: 1.3,
              color: highlighted
                  ? DalmColors.textPrimary
                  : DalmColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: DalmTypography.caption.copyWith(
              fontSize: 13,
              fontWeight: highlighted ? FontWeight.w700 : FontWeight.w400,
              color: highlighted
                  ? DalmColors.textPrimary
                  : DalmColors.textSecondary,
            ),
          ),
          Text(
            range,
            textAlign: TextAlign.center,
            style: DalmTypography.caption.copyWith(
              fontSize: 11,
              color: DalmColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
