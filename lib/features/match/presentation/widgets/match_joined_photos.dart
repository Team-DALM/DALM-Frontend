import 'package:dalm/core/widgets/dalm_photo_fade.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';

/// 나의 장면과 낯선 이의 장면을 한 장으로 이어 붙인 사진.
///
/// 사진은 올릴 때 4:5로 잘리므로, 두 장을 붙인 전체를 8:5로 두어
/// 어느 쪽도 더 잘리지 않게 한다. 순간들 탭의 닮은 순간 타일과 같은 비율이다.
class MatchJoinedPhotos extends StatelessWidget {
  const MatchJoinedPhotos({
    super.key,
    required this.myImage,
    required this.partnerImage,
    this.bleed = false,
  });

  final ImageProvider myImage;
  final ImageProvider partnerImage;

  /// 화면 가장자리까지 채울 때: 모서리·비율·이름 없이 주어진 자리를 다 채운다.
  final bool bleed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final myLabel = l10n.commonMyScene;
    final partnerLabel = l10n.commonStrangerScene;
    if (bleed) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _Half(image: myImage, label: myLabel, showLabel: false),
          ),
          const SizedBox(width: 1),
          Expanded(
            child: _Half(
              image: partnerImage,
              label: partnerLabel,
              showLabel: false,
            ),
          ),
        ],
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 8 / 5,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _Half(image: myImage, label: myLabel),
            ),
            const SizedBox(width: 1),
            Expanded(
              child: _Half(image: partnerImage, label: partnerLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class _Half extends StatelessWidget {
  const _Half({
    required this.image,
    required this.label,
    this.showLabel = true,
  });

  final ImageProvider image;
  final String label;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: label,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image(
            image: image,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
            frameBuilder: dalmPhotoFade,
            errorBuilder: (context, error, stackTrace) => ColoredBox(
              color: DalmColors.surfaceMuted,
              child: Center(
                child: Icon(
                  CupertinoIcons.photo,
                  color: DalmColors.textSecondary,
                  semanticLabel: context.l10n.commonPhotoLoadFailed,
                ),
              ),
            ),
          ),
          if (showLabel) ...[
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0x99000000)],
                  stops: [.6, 1],
                ),
              ),
            ),
            Positioned(
              left: 14,
              right: 8,
              bottom: 12,
              child: ExcludeSemantics(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DalmTypography.body.copyWith(
                    fontSize: 14,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
