import 'package:dalm/l10n/l10n.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_photo_frame.dart';
import 'package:dalm/features/safety/presentation/widgets/safety_outline_button.dart';
import 'package:dalm/features/safety/presentation/widgets/safety_row.dart';
import 'package:flutter/material.dart';

class HiddenPostcardItem {
  const HiddenPostcardItem({
    required this.id,
    required this.image,
    required this.hiddenAt,
    required this.title,
  });

  final String id;
  final ImageProvider image;
  final String hiddenAt;
  final String title;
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
    return SafetyRow(
      child: Row(
        children: [
          SizedBox(
            width: 64,
            height: 80,
            child: DalmPhotoFrame(
              image: item.image,
              borderRadius: BorderRadius.circular(8),
              semanticLabel: item.title,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: DalmTypography.body.copyWith(
                    fontSize: 15,
                    color: DalmColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.hiddenAt,
                  style: DalmTypography.caption.copyWith(
                    color: DalmColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SafetyOutlineButton(
            label: context.l10n.safetyHiddenRestore,
            onPressed: onRestore,
          ),
        ],
      ),
    );
  }
}
