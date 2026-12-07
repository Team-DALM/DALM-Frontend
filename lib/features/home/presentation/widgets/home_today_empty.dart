part of 'home_today_section.dart';

// 오늘의 사진 등록 전 UI
class _EmptyTodayView extends StatelessWidget {
  const _EmptyTodayView({
    required this.canRegister,
    required this.layout,
    required this.onPhotoUpload,
  });

  final bool canRegister;
  final HomeTodaySectionLayout layout;
  final VoidCallback onPhotoUpload;

  static const double _cardRadius = 8;

  @override
  Widget build(BuildContext context) {
    final isCompact = layout == HomeTodaySectionLayout.compact;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HomeHeadline(
          title: '오늘, 어떤 장면을\n남기고 싶나요?',
          description: '잘 찍은 사진보다 마음에 남은 한 장이면 충분해요.',
        ),
        const SizedBox(height: 24),
        Opacity(
          opacity: canRegister ? 1 : 0.5,
          child: AspectRatio(
            aspectRatio: isCompact ? 1.5 : 1.08,
            child: Semantics(
              button: canRegister,
              label: canRegister ? '오늘 사진 남기기' : '현재 사진을 등록할 수 없음',
              child: CustomPaint(
                foregroundPainter: const _DashedBorderPainter(
                  color: DalmColors.border,
                  borderRadius: _cardRadius,
                ),
                child: Material(
                  color: DalmColors.surface,
                  borderRadius: BorderRadius.circular(_cardRadius),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: canRegister ? onPhotoUpload : null,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const _AddPhotoIcon(),
                          const SizedBox(height: 14),
                          Text(
                            '오늘의 사진 한 장 남기기',
                            style: DalmTypography.bodyBold.copyWith(
                              color: DalmColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            canRegister
                                ? '하루에 단 한 장만 기록할 수 있어요.'
                                : '지금은 사진을 등록할 수 없어요.',
                            textAlign: TextAlign.center,
                            style: DalmTypography.caption.copyWith(
                              color: DalmColors.textSecondary,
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
        ),
      ],
    );
  }
}

// 카메라 icon UI
class _AddPhotoIcon extends StatelessWidget {
  const _AddPhotoIcon();

  static const double _backgroundSize = 52;
  static const double _iconSize = 30;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _backgroundSize,
      height: _backgroundSize,
      decoration: const BoxDecoration(
        color: DalmColors.surfaceMuted,
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.add,
        size: _iconSize,
        color: DalmColors.secondaryAction,
      ),
    );
  }
}

// 점선 Border UI
class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.borderRadius});

  final Color color;
  final double borderRadius;

  static const double _strokeWidth = 1;
  static const double _dashLength = 5;
  static const double _gapLength = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(
      _strokeWidth / 2,
      _strokeWidth / 2,
      size.width - _strokeWidth,
      size.height - _strokeWidth,
    );

    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(borderRadius)));

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth;

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;

      while (distance < metric.length) {
        final end = distance + _dashLength > metric.length
            ? metric.length
            : distance + _dashLength;

        canvas.drawPath(metric.extractPath(distance, end), paint);

        distance += _dashLength + _gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.borderRadius != borderRadius;
  }
}
