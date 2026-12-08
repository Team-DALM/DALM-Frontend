import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_photo_frame.dart';
import 'package:dalm/features/safety/presentation/widgets/safety_outline_button.dart';
import 'package:flutter/material.dart';

class HiddenLetterItem {
  const HiddenLetterItem({
    required this.id,
    required this.image,
    required this.hiddenAt,
    required this.direction,
    required this.message,
  });

  final String id;
  final ImageProvider image;
  final String hiddenAt;
  final String direction;
  final String message;
}

class HiddenLetterCard extends StatelessWidget {
  const HiddenLetterCard({
    super.key,
    required this.item,
    required this.onRestore,
  });

  final HiddenLetterItem item;
  final VoidCallback? onRestore;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 142,
      child: Material(
        color: DalmColors.surface,
        borderRadius: BorderRadius.circular(9),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 96,
                height: 120,
                child: DalmPhotoFrame(
                  image: item.image,
                  borderRadius: BorderRadius.circular(6),
                  semanticLabel: '숨긴 엽서의 사진',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Container(
                  height: 120,
                  padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                  decoration: BoxDecoration(
                    color: DalmColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${item.hiddenAt} · ${item.direction}',
                        style: DalmTypography.caption.copyWith(
                          fontSize: 8,
                          color: DalmColors.secondaryAction,
                        ),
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
                              style: DalmTypography.postcardBody.copyWith(
                                fontSize: 13,
                                color: DalmColors.textInk,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SafetyOutlineButton(
                            label: '다시 표시',
                            width: 80,
                            height: 30,
                            onPressed: onRestore,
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
      ),
    );
  }
}
