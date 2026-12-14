import 'dart:io';

import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_photo_frame.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// 거절된 사진을 어둡게 덮고 가운데 표시와 안내 글을 얹는다.
class PhotoRejectedImage extends StatelessWidget {
  const PhotoRejectedImage({super.key, required this.imagePath});

  final String imagePath;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const Key('photoRejectedImage'),
      width: 240,
      child: DalmPhotoFrame(
        image: FileImage(File(imagePath)),
        borderRadius: BorderRadius.circular(6),
        semanticLabel: context.l10n.photoRejectedImageSemantics,
        overlay: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: DalmColors.overlay),
            Center(
              child: Image.asset(
                'assets/icons/photo_analysis_rejected.png',
                width: 68,
                height: 68,
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 30,
              child: Text(
                context.l10n.photoRejectedImageNotUploaded,
                textAlign: TextAlign.center,
                style: DalmTypography.caption.copyWith(
                  fontSize: 12,
                  color: DalmColors.textInverse,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
