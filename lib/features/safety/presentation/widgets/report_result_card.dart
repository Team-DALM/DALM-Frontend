import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:flutter/material.dart';

class ReportResultCard extends StatelessWidget {
  const ReportResultCard({
    super.key,
    required this.reportId,
    this.processingTime = '최대 24시간',
  });

  final String reportId;
  final String processingTime;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _DashedBorderPainter(
        color: DalmColors.warmBorder,
        radius: 8,
      ),
      child: Container(
        width: double.infinity,
        height: 350,
        padding: const EdgeInsets.fromLTRB(20, 54, 20, 38),
        decoration: BoxDecoration(
          color: DalmColors.surface,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: DalmColors.surfaceMuted,
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                'assets/icons/eyes.png',
                width: 38,
                height: 38,
              ),
            ),
            const SizedBox(height: 15),
            Text(
              '신고한 사진을 숨겼어요.',
              style: DalmTypography.bodyBold.copyWith(
                fontSize: 12,
                color: DalmColors.textInk,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              '검토 결과는 알림으로 알려드릴게요.',
              style: DalmTypography.caption.copyWith(
                fontSize: 9,
                color: DalmColors.textSecondary,
              ),
            ),
            const SizedBox(height: 30),
            const Divider(height: 1, color: DalmColors.border),
            const SizedBox(height: 21),
            _ResultRow(label: '접수 번호', value: reportId),
            const SizedBox(height: 18),
            _ResultRow(label: '처리 예상', value: processingTime),
          ],
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: DalmTypography.caption.copyWith(
            fontSize: 8,
            color: DalmColors.textSecondary,
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: DalmTypography.caption.copyWith(
              fontSize: 9,
              color: DalmColors.textInk,
            ),
          ),
        ),
      ],
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.5),
          Radius.circular(radius),
        ),
      );
    final metric = path.computeMetrics().single;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const dashLength = 4.0;
    const gapLength = 4.0;

    for (
      double distance = 0;
      distance < metric.length;
      distance += dashLength + gapLength
    ) {
      canvas.drawPath(
        metric.extractPath(
          distance,
          (distance + dashLength).clamp(0, metric.length).toDouble(),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return color != oldDelegate.color || radius != oldDelegate.radius;
  }
}
