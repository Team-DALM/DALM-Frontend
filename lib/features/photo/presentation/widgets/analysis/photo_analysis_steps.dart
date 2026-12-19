import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// 사진 등록 단계 표시. 첫 단계는 사진 올리기다.
class PhotoAnalysisSteps extends StatelessWidget {
  const PhotoAnalysisSteps({
    super.key,
    required this.position,
    this.activeOpacity = 1,
  });

  /// 단계 수.
  static const stepCount = 5;

  /// 0부터 [stepCount] - 1까지의 진행 위치. 정수면 그 단계에 서 있다.
  final double position;

  /// 현재 단계 점의 불투명도. 시간을 모르는 동안 은은하게 깜빡인다.
  final double activeOpacity;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final labels = [
      l10n.photoAnalysisStepUpload,
      l10n.photoAnalysisStepScene,
      l10n.photoAnalysisStepLightAndColor,
      l10n.commonComposition,
      l10n.photoAnalysisStepSafety,
    ];
    assert(labels.length == stepCount);
    final clamped = position.clamp(0.0, (stepCount - 1).toDouble());
    final activeStep = clamped.floor();

    return Column(
      key: const Key('photoAnalysisSteps'),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: List.generate(stepCount * 2 - 1, (index) {
              final step = index ~/ 2;
              if (index.isOdd) {
                final fill = (clamped - step).clamp(0.0, 1.0);
                return Expanded(
                  child: SizedBox(
                    height: 1,
                    child: ColoredBox(
                      color: DalmColors.border,
                      child: FractionallySizedBox(
                        alignment: AlignmentDirectional.centerStart,
                        widthFactor: fill,
                        child: const ColoredBox(
                          color: DalmColors.emotionalAccent,
                        ),
                      ),
                    ),
                  ),
                );
              }

              final isActive = step == activeStep;
              final color = step < activeStep
                  ? DalmColors.secondaryAction
                  : isActive
                  ? DalmColors.emotionalAccent.withValues(alpha: activeOpacity)
                  : DalmColors.border;
              final size = isActive ? 10.0 : 8.0;
              return Container(
                key: isActive ? const Key('photoAnalysisActiveStep') : null,
                width: size,
                height: size,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              );
            }),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          // 좁은 화면에서는 다섯 칸이 넘치지 않게 글자 칸이 줄어든다.
          children: labels
              .map(
                (label) => Flexible(
                  child: SizedBox(
                    width: 58,
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: DalmTypography.caption.copyWith(
                        fontSize: 12,
                        color: DalmColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
