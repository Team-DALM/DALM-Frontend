import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_photo_pair.dart';
import 'package:flutter/material.dart';

class PostcardComposeCard extends StatelessWidget {
  const PostcardComposeCard({
    super.key,
    required this.myImage,
    required this.theirImage,
    required this.controller,
    this.maxLength = 120,
  });

  final ImageProvider myImage;
  final ImageProvider theirImage;
  final TextEditingController controller;
  final int maxLength;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 600),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: DalmColors.surfaceMuted,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Stack(
          children: [
            const Positioned.fill(
              child: IgnorePointer(child: _CardDashedEdgeLines()),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 32, 22, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DalmPhotoPair(
                    leftImage: myImage,
                    rightImage: theirImage,
                    status: DalmPhotoPairStatus.revealed,
                    imageAspectRatio: 4 / 5,
                    gap: 50,
                    connectorWidth: 50,
                  ),
                  const SizedBox(height: 9),
                  const Row(
                    children: [
                      Expanded(child: _PhotoCaption('나의 장면')),
                      SizedBox(width: 50),
                      Expanded(child: _PhotoCaption('닮은 시선')),
                    ],
                  ),
                  const SizedBox(height: 17),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'TO. THEIR',
                        style: DalmTypography.caption.copyWith(
                          fontSize: 9,
                          letterSpacing: 0.4,
                          color: DalmColors.secondaryAction,
                        ),
                      ),
                      const _PostalMarkIcon(),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _LinedMessageField(
                    controller: controller,
                    maxLength: maxLength,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '상대에게 건네고 싶은 마음을 적어주세요.',
                          style: DalmTypography.caption.copyWith(
                            fontSize: 10,
                            color: DalmColors.textDisabled,
                          ),
                        ),
                      ),
                      ValueListenableBuilder<TextEditingValue>(
                        valueListenable: controller,
                        builder: (context, value, _) => Text(
                          '${value.text.length} / $maxLength',
                          style: DalmTypography.caption.copyWith(
                            fontSize: 9,
                            color: DalmColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  const _PrivacyNotice(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardDashedEdgeLines extends StatelessWidget {
  const _CardDashedEdgeLines();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: const _CardDashedEdgePainter());
  }
}

class _CardDashedEdgePainter extends CustomPainter {
  const _CardDashedEdgePainter();

  static const _edgeInset = 12.0;
  static const _horizontalInset = 12.0;
  static const _dashWidth = 3.0;
  static const _dashGap = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = DalmColors.warmBorder
      ..strokeWidth = 1;

    _drawDashedLine(canvas, paint, _edgeInset, size.width);
    _drawDashedLine(canvas, paint, size.height - _edgeInset, size.width);
  }

  void _drawDashedLine(Canvas canvas, Paint paint, double y, double width) {
    var x = _horizontalInset;
    final endX = width - _horizontalInset;

    while (x < endX) {
      final dashEnd = x + _dashWidth < endX ? x + _dashWidth : endX;
      canvas.drawLine(Offset(x, y), Offset(dashEnd, y), paint);
      x += _dashWidth + _dashGap;
    }
  }

  @override
  bool shouldRepaint(covariant _CardDashedEdgePainter oldDelegate) => false;
}

class _PhotoCaption extends StatelessWidget {
  const _PhotoCaption(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      textAlign: TextAlign.center,
      style: DalmTypography.caption.copyWith(
        fontSize: 9,
        color: DalmColors.textSecondary,
      ),
    );
  }
}

class _LinedMessageField extends StatelessWidget {
  const _LinedMessageField({required this.controller, required this.maxLength});

  final TextEditingController controller;
  final int maxLength;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 206,
      child: Stack(
        children: [
          const Positioned.fill(child: _WritingLines()),
          TextField(
            key: const Key('postcardMessageField'),
            controller: controller,
            maxLength: maxLength,
            maxLines: 6,
            textInputAction: TextInputAction.done,
            style: DalmTypography.postcardBody.copyWith(
              color: DalmColors.textInk,
              height: 1.85,
            ),
            decoration: InputDecoration(
              counterText: '',
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }
}

class _WritingLines extends StatelessWidget {
  const _WritingLines();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: List.generate(
        6,
        (index) => Positioned(
          top: 29.0 + (index * 30.0),
          left: 0,
          right: 0,
          child: const Divider(
            height: 1,
            thickness: 1,
            color: DalmColors.warmBorder,
          ),
        ),
      ),
    );
  }
}

class _PrivacyNotice extends StatelessWidget {
  const _PrivacyNotice();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: const BoxDecoration(
            color: Color(0xFFE7EBF2),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.lock_outline_rounded,
            size: 13,
            color: DalmColors.secondaryAction,
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '이름과 촬영 정보는 공개되지 않아요.',
                style: DalmTypography.caption.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: DalmColors.textInk,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '보낸 후에는 수정하거나 취소할 수 없어요.',
                style: DalmTypography.caption.copyWith(
                  fontSize: 9,
                  color: DalmColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PostalMarkIcon extends StatelessWidget {
  const _PostalMarkIcon();

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/icons/postal_mark.png',
      width: 60,
      height: 30,
      fit: BoxFit.contain,
      semanticLabel: 'DALM 우편 소인',
    );
  }
}
