import 'dart:math' as math;

import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:flutter/material.dart';

/// 등록할 사진의 4:5 비율을 미리 보여주는 빈 영역. 누르면 앨범이 열린다.
class PhotoEmptyPlaceholder extends StatelessWidget {
  const PhotoEmptyPlaceholder({super.key, this.onTap, this.width = 280});

  /// 빈 영역의 너비. 높이는 실제 사진처럼 4:5로 정해진다.
  final double width;

  /// 빈 영역을 눌렀을 때 실행할 동작. 없으면 누를 수 없다.
  final VoidCallback? onTap;

  static const _radius = BorderRadius.all(Radius.circular(12));

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: '앨범에서 사진 고르기',
      child: SizedBox(
        // 높이도 정해 둬야 화면 높이를 잴 때 화면 너비 기준으로 잘못 크게 잡지 않는다.
        width: width,
        height: width * 5 / 4,
        child: AspectRatio(
          aspectRatio: 4 / 5,
          child: CustomPaint(
            foregroundPainter: const _DashedRoundedBorderPainter(),
            child: Material(
              color: DalmColors.surfaceMuted,
              borderRadius: _radius,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                borderRadius: _radius,
                child: const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _AddPhotoIcon(),
                      SizedBox(height: 15),
                      Text(
                        '사진 한 장',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: DalmTypography.pretendard,
                          fontSize: 14,
                          height: 1.2,
                          fontWeight: FontWeight.w700,
                          color: DalmColors.textInk,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '4:5 세로 비율로 기록돼요.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: DalmTypography.pretendard,
                          fontSize: 12,
                          height: 1.3,
                          color: DalmColors.textWarm,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 빈 사진 영역 중앙의 추가 아이콘
class _AddPhotoIcon extends StatelessWidget {
  const _AddPhotoIcon();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(
      dimension: 62,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: DalmColors.background,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.add,
          size: 30,
          weight: 200,
          color: DalmColors.secondaryAction,
        ),
      ),
    );
  }
}

/// 빈 사진 영역의 점선 테두리
class _DashedRoundedBorderPainter extends CustomPainter {
  const _DashedRoundedBorderPainter();

  static const _radius = Radius.circular(12);
  static const _dashLength = 6.0;
  static const _gapLength = 7.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = DalmColors.warmBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, _radius).deflate(0.5),
      );

    for (final metric in path.computeMetrics()) {
      for (
        double distance = 0;
        distance < metric.length;
        distance += _dashLength + _gapLength
      ) {
        canvas.drawPath(
          metric.extractPath(
            distance,
            math.min(distance + _dashLength, metric.length),
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
