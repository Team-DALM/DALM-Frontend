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
    required this.characterCount,
    this.maxLength = 120,
  });

  final ImageProvider myImage;
  final ImageProvider theirImage;
  final TextEditingController controller;
  final int characterCount;
  final int maxLength;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: DalmColors.surfaceMuted,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: DalmColors.warmBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DalmPhotoPair(
              leftImage: myImage,
              rightImage: theirImage,
              status: DalmPhotoPairStatus.revealed,
              imageAspectRatio: 4 / 5,
            ),
            const SizedBox(height: 9),
            const Row(
              children: [
                Expanded(child: _PhotoCaption('나의 장면')),
                SizedBox(width: 8),
                Expanded(child: _PhotoCaption('닮은 시선')),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TO. THEIR',
                  style: DalmTypography.caption.copyWith(
                    fontSize: 9,
                    letterSpacing: 0.4,
                    color: DalmColors.secondaryAction,
                  ),
                ),
                const _PostcardStamp(),
              ],
            ),
            TextField(
              key: const Key('postcardMessageField'),
              controller: controller,
              maxLength: maxLength,
              minLines: 4,
              maxLines: 4,
              style: DalmTypography.serifBody.copyWith(
                color: DalmColors.textInk,
                height: 1.7,
              ),
              decoration: InputDecoration(
                hintText: '오늘 당신의 장면 덕분에\n제 하루도 조금 다르게 보였어요.',
                hintStyle: DalmTypography.serifBody.copyWith(
                  color: DalmColors.textWarm,
                  height: 1.7,
                ),
                counterText: '',
                border: InputBorder.none,
                contentPadding: const EdgeInsets.only(top: 8),
              ),
            ),
            const _WritingLines(),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '상대에게 건네고 싶은 마음을 적어주세요.',
                    style: DalmTypography.caption.copyWith(
                      fontSize: 9,
                      color: DalmColors.textDisabled,
                    ),
                  ),
                ),
                Text(
                  '$characterCount / $maxLength',
                  style: DalmTypography.caption.copyWith(
                    fontSize: 9,
                    color: DalmColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const _PrivacyNotice(),
          ],
        ),
      ),
    );
  }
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

class _WritingLines extends StatelessWidget {
  const _WritingLines();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        3,
        (_) => const Padding(
          padding: EdgeInsets.only(bottom: 22),
          child: Divider(height: 1, color: DalmColors.warmBorder),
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

class _PostcardStamp extends StatelessWidget {
  const _PostcardStamp();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 62,
      height: 34,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          Positioned(
            right: 0,
            child: Column(
              children: List.generate(
                3,
                (_) => Container(
                  width: 30,
                  height: 1,
                  margin: const EdgeInsets.symmetric(vertical: 2),
                  color: DalmColors.matched,
                ),
              ),
            ),
          ),
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: DalmColors.matched),
            ),
            alignment: Alignment.center,
            child: Text(
              'DALM\nONE NOTE',
              textAlign: TextAlign.center,
              style: DalmTypography.caption.copyWith(
                fontSize: 5,
                height: 1.1,
                color: DalmColors.matched,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
