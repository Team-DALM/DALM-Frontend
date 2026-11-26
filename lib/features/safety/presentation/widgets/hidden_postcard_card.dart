import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_photo_frame.dart';
import 'package:flutter/material.dart';

class HiddenPostcardItem {
  const HiddenPostcardItem({
    required this.id,
    required this.image,
    required this.hiddenAt,
    required this.title,
    required this.description,
  });

  final String id;
  final ImageProvider image;
  final String hiddenAt;
  final String title;
  final String description;
}

class HiddenPostcardCard extends StatelessWidget {
  const HiddenPostcardCard({
    super.key,
    required this.item,
    required this.onRestore,
  });

  final HiddenPostcardItem item;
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
              width: 96,
              child: DalmPhotoFrame(
                image: item.image,
                borderRadius: BorderRadius.circular(6),
                semanticLabel: item.title,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.hiddenAt,
                    style: DalmTypography.caption.copyWith(
                      fontSize: 9,
                      color: DalmColors.secondaryAction,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: DalmTypography.bodyBold.copyWith(
                      fontSize: 12,
                      color: DalmColors.textInk,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: DalmTypography.caption.copyWith(
                      fontSize: 9,
                      color: DalmColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: SizedBox(
                      width: 80,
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
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
