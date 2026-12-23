import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../app/theme/dalm_colors.dart';
import '../../app/theme/dalm_typography.dart';
import '../../l10n/l10n.dart';

enum DalmPhotoPairStatus { searching, hidden, revealed }

class DalmPhotoPair extends StatelessWidget {
  const DalmPhotoPair({
    super.key,
    required this.leftImage,
    required this.status,
    this.rightImage,
    this.hiddenLabel,
    this.imageAspectRatio = _defaultImageAspectRatio,
    this.gap = _defaultGap,
    this.connectorWidth = _defaultConnectorWidth,
  }) : assert(
         status == DalmPhotoPairStatus.searching || rightImage != null,
         'hidden 또는 revealed 상태에서는 오른쪽 이미지가 필요합니다.',
       );

  final ImageProvider leftImage;
  final ImageProvider? rightImage;
  final DalmPhotoPairStatus status;

  /// 가려진 사진 위에 얹는 글. 주지 않으면 화면 언어의 기본 문구를 쓴다.
  final String? hiddenLabel;
  final double imageAspectRatio;
  final double gap;
  final double connectorWidth;

  static const double _defaultImageAspectRatio = 3 / 4; // 사진 가로, 세로 비율
  static const double _defaultGap = 8;
  static const double _borderRadius = 6;
  static const double _defaultConnectorWidth = 14;
  static const double _connectorLineHeight = 1;
  static const double _connectorDotSize = 6;

  // dalm_photo_pair widget
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildFrame(_buildImage(leftImage))),
            SizedBox(width: gap),
            Expanded(child: _buildFrame(_buildRightContent(context))),
          ],
        ),
        _buildConnector(),
      ],
    );
  }

  Widget _buildConnector() {
    return SizedBox(
      width: connectorWidth,
      height: _connectorDotSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: connectorWidth,
            height: _connectorLineHeight,
            color: DalmColors.emotionalAccent,
          ),
          Container(
            width: _connectorDotSize,
            height: _connectorDotSize,
            decoration: const BoxDecoration(
              color: DalmColors.emotionalAccent,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFrame(Widget child) {
    return AspectRatio(
      aspectRatio: imageAspectRatio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_borderRadius),
        child: child,
      ),
    );
  }

  Widget _buildImage(ImageProvider image) {
    return Image(
      image: image,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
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
    );
  }

  Widget _buildRightContent(BuildContext context) {
    return switch (status) {
      DalmPhotoPairStatus.searching => _buildSearchingPlaceholder(),
      DalmPhotoPairStatus.hidden => _buildHiddenImage(context, rightImage!),
      DalmPhotoPairStatus.revealed => _buildImage(rightImage!),
    };
  }

  Widget _buildSearchingPlaceholder() {
    return Image.asset(
      'assets/images/matching_placeholder.png',
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
    );
  }

  Widget _buildHiddenImage(BuildContext context, ImageProvider image) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: _buildImage(image),
        ),
        ColoredBox(color: DalmColors.surface.withValues(alpha: 0.72)),
        Center(
          child: Text(
            hiddenLabel ?? context.l10n.corePhotoPairHiddenLabel,
            textAlign: TextAlign.center,
            style: DalmTypography.caption.copyWith(
              color: DalmColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
