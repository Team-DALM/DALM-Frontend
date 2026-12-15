import 'dart:io';

import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/core/widgets/dalm_photo_frame.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// 보내지 못한 사진. 옅게 덮고 가운데에 상태 아이콘을 올린다.
class PhotoUploadFailureImage extends StatelessWidget {
  const PhotoUploadFailureImage({
    super.key,
    required this.imagePath,
    this.width = 72,
    this.icon,
    this.iconColor = DalmColors.textPrimary,
  });

  final String imagePath;
  final double width;
  final IconData? icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const Key('photoUploadFailureImage'),
      width: width,
      child: DalmPhotoFrame(
        image: FileImage(File(imagePath)),
        borderRadius: BorderRadius.circular(width >= 120 ? 18 : 6),
        semanticLabel: context.l10n.photoUploadFailureImageSemantics,
        overlay: ColoredBox(
          color: DalmColors.background.withValues(
            alpha: icon == null ? .38 : .62,
          ),
          child: icon == null
              ? null
              : Center(child: Icon(icon, size: 40, color: iconColor)),
        ),
      ),
    );
  }
}
