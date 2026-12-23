import 'dart:async';
import 'dart:ui' as ui;

import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/core/widgets/dalm_word_text.dart';
import 'package:dalm/features/photo/data/services/photo_jpeg_encoder.dart';
import 'package:dalm/features/photo/data/services/photo_temporary_file_manager.dart';
import 'package:dalm/features/photo/presentation/routes/photo_flow_coordinator.dart';
import 'package:dalm/features/photo/presentation/view_models/photo_upload_task_view_model.dart';
import 'package:dalm/features/photo/presentation/widgets/crop/photo_crop_toolbar.dart';
import 'package:dalm/features/photo/presentation/widgets/crop/photo_crop_viewport.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 선택한 사진을 4:5 비율로 맞추는 화면
class PhotoCropScreen extends ConsumerStatefulWidget {
  const PhotoCropScreen({super.key, required this.imagePath, this.onCompleted});

  final String imagePath;
  final ValueChanged<String>? onCompleted;

  @override
  ConsumerState<PhotoCropScreen> createState() => _PhotoCropScreenState();
}

class _PhotoCropScreenState extends ConsumerState<PhotoCropScreen> {
  final _cropBoundaryKey = GlobalKey();
  final _transformationController = TransformationController();

  int _quarterTurns = 0;
  bool _isExporting = false;
  bool _isImageReady = false;

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _reset() {
    // 사진 확대, 이동, 회전 상태 초기화
    _transformationController.value = Matrix4.identity();
    setState(() => _quarterTurns = 0);
  }

  void _rotate() {
    // 사진을 시계 방향으로 90도 회전
    _transformationController.value = Matrix4.identity();
    setState(() => _quarterTurns = (_quarterTurns + 1) % 4);
  }

  Future<void> _complete() async {
    // 이미지 로드 전 또는 저장 중 중복 실행 방지
    if (_isExporting || !_isImageReady) return;

    setState(() => _isExporting = true);

    try {
      late final String outputPath;
      try {
        outputPath = await _exportCroppedPhoto();
      } catch (_) {
        if (mounted) _showExportFailure();
        return;
      }

      if (!mounted) return;
      if (widget.onCompleted case final callback?) {
        callback(outputPath);
        return;
      }

      // 여기서 기다리지 않고 바로 분석 화면으로 간다. 업로드는 화면 밖에서
      // 이어지므로 홈으로 나가도 계속된다.
      unawaited(ref.read(photoUploadTaskProvider.notifier).start(outputPath));
      PhotoFlowCoordinator.openUploading(context);
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<String> _exportCroppedPhoto() async {
    // 화면에 보이는 크롭 영역을 JPEG 파일로 저장
    await WidgetsBinding.instance.endOfFrame;
    final boundary =
        _cropBoundaryKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
    if (boundary == null) throw StateError('Crop boundary is unavailable.');

    // 330 x 412.5 영역을 1320 x 1650의 정확한 4:5 비율로 출력
    final image = await boundary.toImage(pixelRatio: 4);
    try {
      final byteData = await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      if (byteData == null) throw StateError('Crop image encoding failed.');

      final jpegBytes = await PhotoJpegEncoder.encode(
        rgbaBytes: byteData.buffer.asUint8List(),
        width: image.width,
        height: image.height,
      );
      return await PhotoTemporaryFileManager.createJpeg(jpegBytes);
    } finally {
      image.dispose();
    }
  }

  void _showExportFailure() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: DalmWordText(context.l10n.photoCropExportFailed)),
      );
  }

  void _setImageReady(bool isReady) {
    if (_isImageReady == isReady) return;
    setState(() => _isImageReady = isReady);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isExporting,
      // 먹색 바탕이라 위쪽 시계와 배터리를 흰색으로 둔다.
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: DalmColors.photoEditorBackground,
          body: SafeArea(
            child: Column(
              children: [
                _CropHeader(
                  canProceed: !_isExporting && _isImageReady,
                  onBack: _isExporting
                      ? null
                      : () => Navigator.of(context).maybePop(),
                  onNext: _complete,
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final cropAreaWidth = constraints.maxWidth.clamp(
                        0.0,
                        390.0,
                      );
                      final designScale = cropAreaWidth / 390;
                      final cropAreaHeight = 490 * designScale;
                      final cropWidth = (cropAreaWidth - 60).clamp(0.0, 330.0);

                      return SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Column(
                            children: [
                              PhotoCropViewport(
                                imagePath: widget.imagePath,
                                boundaryKey: _cropBoundaryKey,
                                transformationController:
                                    _transformationController,
                                quarterTurns: _quarterTurns,
                                areaWidth: cropAreaWidth,
                                areaHeight: cropAreaHeight,
                                cropWidth: cropWidth,
                                onImageReadyChanged: _setImageReady,
                              ),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minHeight: 48,
                                ),
                                child: Center(
                                  child: _isExporting
                                      ? const _RegistrationProgress()
                                      : DalmWordText(
                                          context.l10n.photoCropHint,
                                          style: DalmTypography.caption
                                              .copyWith(
                                                color: DalmColors
                                                    .photoEditorTextSecondary,
                                              ),
                                        ),
                                ),
                              ),
                              SizedBox(
                                width: (cropAreaWidth - 44).clamp(0.0, 346.0),
                                child: Divider(
                                  key: const Key('photoCropToolbarDivider'),
                                  height: 1,
                                  thickness: 1,
                                  color: DalmColors.textInverse.withValues(
                                    alpha: 0.18,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: cropAreaWidth,
                                child: PhotoCropToolbar(
                                  onReset: _reset,
                                  onRotate: _rotate,
                                ),
                              ),
                              const SizedBox(height: 32),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RegistrationProgress extends StatelessWidget {
  const _RegistrationProgress();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 330),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.l10n.photoCropUploading,
              style: DalmTypography.caption.copyWith(
                color: DalmColors.photoEditorTextSecondary,
              ),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              color: DalmColors.textInverse,
              backgroundColor: DalmColors.photoEditorDivider,
              minHeight: 3,
              borderRadius: const BorderRadius.all(Radius.circular(2)),
              semanticsLabel: context.l10n.photoCropUploadingSemantics,
            ),
          ],
        ),
      ),
    );
  }
}

/// 사진 크롭 화면의 뒤로 가기와 완료 헤더
class _CropHeader extends StatelessWidget {
  const _CropHeader({
    required this.canProceed,
    required this.onBack,
    required this.onNext,
  });

  final bool canProceed;
  final VoidCallback? onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const Key('photoCropHeader'),
      // 다른 화면 앱바와 같은 높이
      height: kToolbarHeight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: NavigationToolbar(
          leading: IconButton(
            tooltip: context.l10n.commonBack,
            onPressed: onBack,
            icon: const Icon(
              CupertinoIcons.chevron_back,
              color: DalmColors.textInverse,
            ),
          ),
          // 높이가 정해진 줄이라 앱 바처럼 글씨 키우기에 한도를 둔다.
          middle: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.34,
            child: Text(
              context.l10n.photoCropTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DalmAppBar.titleStyle.copyWith(
                color: DalmColors.textInverse,
              ),
            ),
          ),
          trailing: TextButton(
            onPressed: canProceed ? onNext : null,
            child: Text(
              context.l10n.photoCropNext,
              style: DalmTypography.caption.copyWith(
                fontWeight: FontWeight.w700,
                color: canProceed
                    ? DalmColors.emotionalAccent
                    : DalmColors.photoEditorTextSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
