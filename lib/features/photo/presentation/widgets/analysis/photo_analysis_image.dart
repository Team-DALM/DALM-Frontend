import 'dart:io';

import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/core/widgets/dalm_photo_frame.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

class PhotoAnalysisImage extends StatelessWidget {
  const PhotoAnalysisImage({
    super.key,
    required this.width,
    required this.imagePath,
  });

  final double width;
  final String imagePath;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const Key('photoAnalysisImage'),
      width: width,
      child: DalmPhotoFrame(
        image: FileImage(File(imagePath)),
        borderRadius: BorderRadius.circular(6),
        semanticLabel: context.l10n.photoAnalysisImageSemantics,
        overlay: ColoredBox(
          color: const Color(0x26000000),
          child: const Center(child: _LoadingIndicator()),
        ),
      ),
    );
  }
}

class _LoadingIndicator extends StatelessWidget {
  const _LoadingIndicator();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('photoAnalysisProgressBadge'),
      width: 52,
      height: 52,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DalmColors.primaryAction.withValues(alpha: 0.78),
        shape: BoxShape.circle,
      ),
      child: const CircularProgressIndicator(
        key: Key('photoAnalysisLoadingIndicator'),
        strokeWidth: 2,
        color: DalmColors.emotionalAccent,
      ),
    );
  }
}
