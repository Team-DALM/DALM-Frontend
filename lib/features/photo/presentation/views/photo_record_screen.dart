import 'package:dalm/core/widgets/dalm_fixed_actions.dart';

import 'dart:io';

import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/core/widgets/dalm_button.dart';
import 'package:dalm/core/widgets/dalm_photo_frame.dart';
import 'package:dalm/core/widgets/dalm_progress_indicator.dart';
import 'package:dalm/features/photo/data/services/photo_temporary_file_manager.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class PhotoRecordScreen extends StatefulWidget {
  const PhotoRecordScreen({
    super.key,
    required this.imagePath,
    required this.photoId,
    this.deleteImageOnDispose = true,
  });

  final String imagePath;
  final String photoId;
  final bool deleteImageOnDispose;

  @override
  State<PhotoRecordScreen> createState() => _PhotoRecordScreenState();
}

class _PhotoRecordScreenState extends State<PhotoRecordScreen> {
  @override
  void dispose() {
    if (widget.deleteImageOnDispose) _deleteTemporaryImage();
    super.dispose();
  }

  Future<void> _deleteTemporaryImage() async {
    await PhotoTemporaryFileManager.deleteOwnedFile(widget.imagePath);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: const DalmAppBar(
        title: '오늘의 기록',
        showBackButton: true,
        leadingWidth: 44,
        dividerIndent: 20,
      ),
      body: SafeArea(
        top: false,
        child: DalmFixedActions(
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '오늘의 장면을 남겼어요.',
                  style: DalmTypography.title.copyWith(
                    fontSize: 20,
                    height: 1.35,
                    color: DalmColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '이제 닮은 시선이 도착할 때까지 천천히 기다려요.',
                  style: DalmTypography.body.copyWith(
                    color: DalmColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: SizedBox(
                    key: const Key('photoRecordImage'),
                    width: 200,
                    child: DalmPhotoFrame(
                      image: FileImage(File(widget.imagePath)),
                      borderRadius: BorderRadius.circular(6),
                      semanticLabel: '오늘 기록으로 남긴 장면',
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                const _SearchStartSection(),
              ],
            ),
          ),
          actions: [
            DalmButton(
              label: '오늘 화면으로 돌아가기',
              onPressed: () => context.go(AppRoutes.home),
            ),
            const SizedBox(height: 8),
            DalmTextAction(
              label: '내 순간 자세히 보기',
              onPressed: () => context.go(AppRoutes.moments),
            ),
          ],
        ),
      ),
    );
  }
}

/// 카드 없이 선으로 나눈 탐색 시작 안내입니다.
class _SearchStartSection extends StatelessWidget {
  const _SearchStartSection();

  @override
  Widget build(BuildContext context) {
    final secondaryCaption = DalmTypography.caption.copyWith(
      color: DalmColors.textSecondary,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 1, color: DalmColors.border),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Text('평행한 순간 탐색 시작', style: DalmTypography.bodyBold),
            ),
            const SizedBox(width: 16),
            Text('1일째 / 7일', style: secondaryCaption),
          ],
        ),
        const SizedBox(height: 20),
        const _SearchTimeline(),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('오늘', style: secondaryCaption),
            Text('7일 후', style: secondaryCaption),
          ],
        ),
        const SizedBox(height: 16),
        const Divider(height: 1, color: DalmColors.border),
        const SizedBox(height: 16),
        Text('업로드 사진이 7일 이내의 사진들과 비교돼요.', style: secondaryCaption),
      ],
    );
  }
}

/// 첫날 점에서 시작해 7일 선을 펼쳐 보여줍니다.
class _SearchTimeline extends StatelessWidget {
  const _SearchTimeline();

  static const firstDotWidth = 14.0;

  @override
  Widget build(BuildContext context) {
    final track = Semantics(
      label: '7일 탐색 중 1일 차',
      child: DalmProgressIndicator.daily(currentDay: 1, showDayLabels: false),
    );

    if (MediaQuery.disableAnimationsOf(context)) return track;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeOutCubic,
      child: track,
      builder: (context, reveal, child) {
        return ClipRect(clipper: _TimelineReveal(reveal), child: child);
      },
    );
  }
}

class _TimelineReveal extends CustomClipper<Rect> {
  const _TimelineReveal(this.reveal);

  final double reveal;

  @override
  Rect getClip(Size size) {
    final firstDot = _SearchTimeline.firstDotWidth.clamp(0, size.width);
    final width = firstDot + (size.width - firstDot) * reveal;
    return Rect.fromLTWH(0, 0, width, size.height);
  }

  @override
  bool shouldReclip(_TimelineReveal oldClipper) => reveal != oldClipper.reveal;
}
