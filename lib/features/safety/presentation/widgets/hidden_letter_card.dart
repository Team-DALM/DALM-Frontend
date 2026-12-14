import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_photo_frame.dart';
import 'package:dalm/features/safety/presentation/widgets/safety_outline_button.dart';
import 'package:dalm/features/safety/presentation/widgets/safety_row.dart';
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
    return SafetyRow(
      child: Row(
        children: [
          SizedBox(
            width: 64,
            height: 80,
            child: DalmPhotoFrame(
              image: item.image,
              borderRadius: BorderRadius.circular(8),
              semanticLabel: '숨긴 엽서의 사진',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: DalmTypography.body.copyWith(
                    fontSize: 15,
                    color: DalmColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${item.hiddenAt} · ${item.direction}',
                  style: DalmTypography.caption.copyWith(
                    color: DalmColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SafetyOutlineButton(label: '다시 표시', onPressed: onRestore),
        ],
      ),
    );
  }
}
