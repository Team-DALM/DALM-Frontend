import 'package:flutter/material.dart';

import '../../app/theme/dalm_colors.dart';
import '../../app/theme/dalm_typography.dart';
import '../../l10n/l10n.dart';

enum _DalmProgressVariant { linear, daily }

class DalmProgressIndicator extends StatelessWidget {
  const DalmProgressIndicator.linear({
    super.key,
    required this.currentDay,
    this.totalDays = 7,
  }) : _variant = _DalmProgressVariant.linear,
       showDayLabels = false,
       isComplete = false,
       onDark = false,
       assert(totalDays > 1, 'totalDays는 2 이상이어야 합니다.'),
       assert(
         currentDay >= 1 && currentDay <= totalDays,
         'currentDay는 1부터 totalDays 사이여야 합니다.',
       );

  const DalmProgressIndicator.daily({
    super.key,
    required this.currentDay,
    this.totalDays = 7,
    this.showDayLabels = true,
    this.isComplete = false,
    this.onDark = false,
  }) : _variant = _DalmProgressVariant.daily,
       assert(!isComplete || currentDay == totalDays, '종료 상태는 마지막 일차여야 합니다.'),
       assert(totalDays > 1, 'totalDays는 2 이상이어야 합니다.'),
       assert(
         currentDay >= 1 && currentDay <= totalDays,
         'currentDay는 1부터 totalDays 사이여야 합니다.',
       );

  final _DalmProgressVariant _variant;

  final int currentDay;
  final int totalDays;
  final bool showDayLabels;

  /// 종료된 탐색은 완료된 선과 종료 라벨을 표시한다.
  final bool isComplete;

  /// 먹색 바탕 위: 남은 선과 점, 일차 글씨를 흰색 계열로 바꾼다.
  final bool onDark;

  Color get _restColor => onDark
      ? DalmColors.textInverse.withValues(alpha: .24)
      : DalmColors.warmBorder;

  Color get _labelColor => onDark
      ? DalmColors.textInverse.withValues(alpha: .72)
      : DalmColors.textSecondary;

  static const double _trackHeight = 2;
  static const double _smallDotSize = 8;
  static const double _currentDotSize = 14;
  static const double _labelGap = 12;

  /// 지나온 날. 선과 점 모두 이 한 가지 색만 쓴다.
  Color get _activeColor =>
      onDark ? DalmColors.textInverse : DalmColors.textPrimary;

  double get _progress {
    return (currentDay - 1) / (totalDays - 1);
  }

  @override
  Widget build(BuildContext context) {
    return switch (_variant) {
      _DalmProgressVariant.linear => _buildLinear(),
      _DalmProgressVariant.daily => _buildDaily(context),
    };
  }

  Widget _buildLinear() {
    return DalmProgressLine(
      // 첫날에도 채운 부분이 보이도록 오늘까지 넣어 센다.
      value: currentDay / totalDays,
      color: _activeColor,
      restColor: _restColor,
    );
  }

  Widget _buildDaily(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildTrack(),

        if (showDayLabels) ...[
          const SizedBox(height: _labelGap),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.coreProgressDayLabel(1),
                style: DalmTypography.caption.copyWith(color: _labelColor),
              ),
              Text(
                isComplete
                    ? l10n.coreProgressDayLabelEnded(totalDays)
                    : l10n.coreProgressDayLabel(totalDays),
                style: DalmTypography.caption.copyWith(color: _labelColor),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildTrack() {
    return SizedBox(
      height: _currentDotSize,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final availableWidth = constraints.maxWidth - _currentDotSize;

          final currentPosition = availableWidth * _progress;

          return Stack(
            children: [
              // 전체 배경 선
              Positioned(
                left: _currentDotSize / 2,
                right: _currentDotSize / 2,
                top: (_currentDotSize - _trackHeight) / 2,
                child: Container(height: _trackHeight, color: _restColor),
              ),

              // 현재 날짜까지 지나온 선
              Positioned(
                left: _currentDotSize / 2,
                width: currentPosition,
                top: (_currentDotSize - _trackHeight) / 2,
                child: Container(height: _trackHeight, color: _activeColor),
              ),

              for (int index = 0; index < totalDays; index++)
                _buildDailyDot(index: index, availableWidth: availableWidth),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDailyDot({required int index, required double availableWidth}) {
    final day = index + 1;
    final isCurrent = day == currentDay;
    final dotSize = isCurrent ? _currentDotSize : _smallDotSize;

    final position = availableWidth * index / (totalDays - 1);

    final left = position + (_currentDotSize - dotSize) / 2;

    final color = day <= currentDay ? _activeColor : _restColor;

    return Positioned(
      left: left,
      top: (_currentDotSize - dotSize) / 2,
      child: Container(
        width: dotSize,
        height: dotSize,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

/// 탐색한 날만큼 채우는 가는 선. 손잡이 없이 한 가지 색만 쓴다.
class DalmProgressLine extends StatelessWidget {
  const DalmProgressLine({
    super.key,
    required this.value,
    this.color = DalmColors.textPrimary,
    this.restColor = DalmColors.warmBorder,
  });

  /// 채운 정도(0~1).
  final double value;
  final Color color;
  final Color restColor;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: restColor,
      child: SizedBox(
        height: 2,
        width: double.infinity,
        child: FractionallySizedBox(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: value.clamp(0, 1).toDouble(),
          child: ColoredBox(color: color),
        ),
      ),
    );
  }
}
