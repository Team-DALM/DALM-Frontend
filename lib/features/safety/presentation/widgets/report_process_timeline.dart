import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:flutter/material.dart';

class ReportProcessStep {
  const ReportProcessStep({
    required this.dateTime,
    required this.title,
    required this.description,
    required this.color,
  });

  final String dateTime;
  final String title;
  final String description;
  final Color color;
}

class ReportProcessTimeline extends StatelessWidget {
  const ReportProcessTimeline({super.key, required this.steps});

  final List<ReportProcessStep> steps;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var index = 0; index < steps.length; index++)
          _TimelineStep(
            step: steps[index],
            showConnector: index < steps.length - 1,
          ),
      ],
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({required this.step, required this.showConnector});

  final ReportProcessStep step;
  final bool showConnector;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 30,
            child: Column(
              children: [
                Container(
                  width: 13,
                  height: 13,
                  decoration: BoxDecoration(
                    color: step.color,
                    shape: BoxShape.circle,
                  ),
                ),
                if (showConnector)
                  Expanded(
                    child: Container(width: 1, color: DalmColors.warmBorder),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: showConnector ? 28 : 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.dateTime,
                    style: DalmTypography.caption.copyWith(
                      fontSize: 8,
                      color: DalmColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    step.title,
                    style: DalmTypography.bodyBold.copyWith(
                      fontSize: 11,
                      color: DalmColors.textInk,
                    ),
                  ),
                  const SizedBox(height: 11),
                  Text(
                    step.description,
                    style: DalmTypography.caption.copyWith(
                      fontSize: 8,
                      color: DalmColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
