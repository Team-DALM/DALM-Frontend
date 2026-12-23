import 'dart:io';

import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_photo_frame.dart';
import 'package:dalm/core/widgets/dalm_spinner.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

class PhotoAnalysisImage extends StatelessWidget {
  const PhotoAnalysisImage({
    super.key,
    required this.width,
    required this.imagePath,
    this.uploadPercent,
  });

  final double width;
  final String imagePath;

  /// 올리는 중이면 보낸 비율(%). 없으면 도는 표시를 보여 준다.
  final int? uploadPercent;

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
          child: Center(child: _LoadingIndicator(uploadPercent: uploadPercent)),
        ),
      ),
    );
  }
}

class _LoadingIndicator extends StatelessWidget {
  const _LoadingIndicator({this.uploadPercent});

  final int? uploadPercent;

  @override
  Widget build(BuildContext context) {
    final percent = uploadPercent;
    if (percent != null) {
      return Semantics(
        label: context.l10n.photoAnalysisUploadPercentSemantics(percent),
        excludeSemantics: true,
        child: Container(
          key: const Key('photoAnalysisUploadPercentBadge'),
          width: 52,
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: DalmColors.primaryAction.withValues(alpha: 0.78),
            shape: BoxShape.circle,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.square(
                dimension: 40,
                child: CircularProgressIndicator(
                  value: percent / 100,
                  strokeWidth: 2,
                  color: DalmColors.emotionalAccent,
                  backgroundColor: Colors.white24,
                ),
              ),
              Text(
                '$percent%',
                style: DalmTypography.caption.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: DalmColors.textInverse,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Container(
      key: const Key('photoAnalysisProgressBadge'),
      width: 52,
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: DalmColors.primaryAction.withValues(alpha: 0.78),
        shape: BoxShape.circle,
      ),
      child: const DalmSpinner(
        key: Key('photoAnalysisLoadingIndicator'),
        size: 24,
        color: DalmColors.textInverse,
      ),
    );
  }
}
