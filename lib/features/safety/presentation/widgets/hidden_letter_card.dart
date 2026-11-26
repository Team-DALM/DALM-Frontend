import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_photo_frame.dart';
import 'package:flutter/material.dart';

class HiddenLetterItem {
  const HiddenLetterItem({
    required this.id,
    required this.image,
    required this.hiddenAt,
    required this.direction,
    required this.message,
    this.showAnonymousBadge = false,
  });

  final String id;
  final ImageProvider image;
  final String hiddenAt;
  final String direction;
  final String message;
  final bool showAnonymousBadge;
}

class HiddenLetterCard extends StatelessWidget {
  const HiddenLetterCard({
    super.key,
    required this.item,
    required this.onRestore,
  });

  final HiddenLetterItem item;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DalmColors.surface,
      borderRadius: BorderRadius.circular(9),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 82,
              child: DalmPhotoFrame(
                image: item.image,
                borderRadius: BorderRadius.circular(6),
                semanticLabel: '숨긴 엽서의 사진',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                constraints: const BoxConstraints(minHeight: 108),
                padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                decoration: BoxDecoration(
                  color: DalmColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${item.hiddenAt} · ${item.direction}',
                            style: DalmTypography.caption.copyWith(
                              fontSize: 8,
                              color: DalmColors.secondaryAction,
                            ),
                          ),
                        ),
                        if (item.showAnonymousBadge)
                          const _AnonymousUsersBadge(),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            item.message,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: DalmTypography.serifBody.copyWith(
                              fontSize: 13,
                              color: DalmColors.textInk,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 76,
                          height: 34,
                          child: OutlinedButton(
                            onPressed: onRestore,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: DalmColors.secondaryAction,
                              padding: EdgeInsets.zero,
                              side: const BorderSide(
                                color: DalmColors.secondaryAction,
                              ),
                              shape: const StadiumBorder(),
                              textStyle: DalmTypography.caption.copyWith(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            child: const Text('다시 표시'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: DalmColors.border),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnonymousUsersBadge extends StatelessWidget {
  const _AnonymousUsersBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 30,
      decoration: BoxDecoration(
        color: DalmColors.surface,
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: const Icon(
        Icons.people_rounded,
        size: 23,
        color: DalmColors.secondaryAction,
      ),
    );
  }
}
