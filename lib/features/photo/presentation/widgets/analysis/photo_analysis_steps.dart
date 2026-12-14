import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:flutter/material.dart';

class PhotoAnalysisSteps extends StatelessWidget {
  const PhotoAnalysisSteps({super.key, required this.progress});

  final Animation<double> progress;

  static const _labels = ['장면 이해', '빛과 색', '구도', '안전 확인'];

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('photoAnalysisSteps'),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: AnimatedBuilder(
            animation: progress,
            builder: (context, _) {
              final position = progress.value * (_labels.length - 1);
              final activeStep = position.floor();

              return Row(
                children: List.generate(_labels.length * 2 - 1, (index) {
                  final step = index ~/ 2;
                  if (index.isOdd) {
                    final fill = (position - step).clamp(0.0, 1.0);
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

                  final color = step < activeStep
                      ? DalmColors.secondaryAction
                      : step == activeStep
                      ? DalmColors.emotionalAccent
                      : DalmColors.border;
                  final size = step == 1 ? 10.0 : 8.0;
                  return Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  );
                }),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: _labels
              .map(
                (label) => SizedBox(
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
              )
              .toList(),
        ),
      ],
    );
  }
}
