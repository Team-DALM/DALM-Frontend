import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_photo_frame.dart';
import 'package:dalm/features/safety/presentation/widgets/safety_outline_button.dart';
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
                  semanticLabel: item.title,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.hiddenAt,
                      style: DalmTypography.caption.copyWith(
                        fontSize: 8,
                        color: DalmColors.secondaryAction,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: DalmTypography.bodyBold.copyWith(
                        fontSize: 11,
                        color: DalmColors.textInk,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      item.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: DalmTypography.caption.copyWith(
                        fontSize: 9,
                        color: DalmColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Align(
                      alignment: Alignment.centerRight,
                      child: SafetyOutlineButton(
                        label: '다시 표시',
                        onPressed: onRestore,
                        height: 30,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
