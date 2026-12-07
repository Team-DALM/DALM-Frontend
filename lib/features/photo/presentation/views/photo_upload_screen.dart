import 'dart:async';

import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/features/photo/domain/entities/photo_camera_permission_status.dart';
import 'package:dalm/features/photo/presentation/view_models/photo_camera_view_model.dart';
import 'package:dalm/features/photo/presentation/view_models/photo_library_view_model.dart';
import 'package:dalm/features/photo/presentation/widgets/upload/camera_permission_dialog.dart';
import 'package:dalm/features/photo/presentation/widgets/upload/camera_settings_dialog.dart';
import 'package:dalm/features/photo/presentation/widgets/upload/photo_empty_placeholder.dart';
import 'package:dalm/features/photo/presentation/widgets/upload/photo_lost_data_recovery.dart';
import 'package:dalm/features/photo/presentation/widgets/upload/photo_source_action_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 카메라 촬영 또는 앨범 선택을 시작하는 사진 등록 화면
class PhotoUploadScreen extends ConsumerStatefulWidget {
  const PhotoUploadScreen({
    super.key,
    this.onCameraPressed,
    this.onGalleryPressed,
    this.onAllowCamera,
    this.onDenyCameraPermission,
    this.onPhotoCaptured,
    this.onPhotoSelected,
  });

  final VoidCallback? onCameraPressed;
  final VoidCallback? onGalleryPressed;
  final VoidCallback? onAllowCamera;
  final VoidCallback? onDenyCameraPermission;
  final ValueChanged<String>? onPhotoCaptured;
  final ValueChanged<String>? onPhotoSelected;

  @override
  ConsumerState<PhotoUploadScreen> createState() => _PhotoUploadScreenState();
}

class _PhotoUploadScreenState extends ConsumerState<PhotoUploadScreen> {
  bool _isChoosingSource = false;

  Future<void> _runSourceAction(Future<void> Function() action) async {
    if (_isChoosingSource) return;
    setState(() => _isChoosingSource = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _isChoosingSource = false);
    }
  }

  Future<void> _openCamera(BuildContext context, WidgetRef ref) async {
    if (widget.onCameraPressed != null) {
      widget.onCameraPressed!();
      return;
    }

    final viewModel = ref.read(photoCameraViewModelProvider);
    late final PhotoCameraPermissionStatus permission;

    try {
      permission = await viewModel.checkPermission();
    } catch (_) {
      if (context.mounted) {
        _showMessage(context, '카메라 권한을 확인하지 못했어요. 잠시 후 다시 시도해 주세요.');
      }
      return;
    }

    if (!context.mounted) {
      return;
    }

    // 현재 권한 상태에 맞는 촬영 흐름만 실행
    switch (permission) {
      case PhotoCameraPermissionStatus.granted:
        final result = await viewModel.takePhoto();
        if (context.mounted) {
          await _handleCameraResult(context, ref, result);
        }
        return;
      case PhotoCameraPermissionStatus.permanentlyDenied:
        await _showCameraSettingsDialog(context, viewModel);
        return;
      case PhotoCameraPermissionStatus.restricted:
        _showMessage(context, '이 기기에서는 카메라 권한을 변경할 수 없어요.');
        return;
      case PhotoCameraPermissionStatus.denied:
        await _requestPermissionAndTakePhoto(context, ref);
        return;
    }
  }

  Future<void> _requestPermissionAndTakePhoto(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final viewModel = ref.read(photoCameraViewModelProvider);
    final result = await viewModel.requestPermissionAndTakePhoto();

    if (!context.mounted) {
      return;
    }

    await _handleCameraResult(context, ref, result);
  }

  Future<void> _handleCameraResult(
    BuildContext context,
    WidgetRef ref,
    PhotoCameraCaptureResult result,
  ) async {
    switch (result.outcome) {
      case PhotoCameraCaptureOutcome.captured:
        widget.onPhotoCaptured?.call(result.photoPath!);
        return;
      case PhotoCameraCaptureOutcome.cancelled:
        return;
      case PhotoCameraCaptureOutcome.permissionDenied:
        await CameraPermissionDialog.show(
          context,
          onAllow:
              widget.onAllowCamera ??
              () {
                unawaited(_requestPermissionAndTakePhoto(context, ref));
              },
          onDeny: widget.onDenyCameraPermission ?? () {},
        );
        return;
      case PhotoCameraCaptureOutcome.permissionPermanentlyDenied:
        await _showCameraSettingsDialog(
          context,
          ref.read(photoCameraViewModelProvider),
        );
        return;
      case PhotoCameraCaptureOutcome.permissionRestricted:
        _showMessage(context, '이 기기에서는 카메라 권한을 변경할 수 없어요.');
        return;
      case PhotoCameraCaptureOutcome.failed:
        _showMessage(context, '카메라를 열지 못했어요. 잠시 후 다시 시도해 주세요.');
        return;
    }
  }

  Future<void> _showCameraSettingsDialog(
    BuildContext context,
    PhotoCameraViewModel viewModel,
  ) {
    return CameraSettingsDialog.show(
      context,
      onOpenSettings: () {
        unawaited(viewModel.openSettings());
      },
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openGallery(BuildContext context, WidgetRef ref) async {
    if (widget.onGalleryPressed != null) {
      widget.onGalleryPressed!();
      return;
    }

    // Photo Picker가 반환한 한 장의 사진 경로를 전달
    final viewModel = ref.read(photoLibraryViewModelProvider);
    final result = await viewModel.selectPhoto();
    if (context.mounted) {
      _handleLibraryResult(context, result);
    }
  }

  void _handleLibraryResult(
    BuildContext context,
    PhotoLibrarySelectionResult result,
  ) {
    switch (result.outcome) {
      case PhotoLibrarySelectionOutcome.selected:
        widget.onPhotoSelected?.call(result.photoPath!);
        return;
      case PhotoLibrarySelectionOutcome.cancelled:
        return;
      case PhotoLibrarySelectionOutcome.failed:
        _showMessage(context, '앨범을 열지 못했어요. 잠시 후 다시 시도해 주세요.');
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const DalmAppBar(
        title: '오늘의 사진',
        showBackButton: true,
        leadingWidth: 44,
        dividerIndent: 20,
        dividerColor: DalmColors.warmBorder,
        titleStyle: TextStyle(
          fontFamily: DalmTypography.pretendard,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: DalmColors.textInk,
        ),
      ),
      body: Stack(
        children: [
          SafeArea(
            top: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        children: [
                          const SizedBox(height: 100),
                          const Align(
                            alignment: Alignment(0.04, 0),
                            child: PhotoEmptyPlaceholder(),
                          ),
                          const SizedBox(height: 70),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Column(
                              children: [
                                PhotoSourceActionCard(
                                  icon: Icons.photo_camera_outlined,
                                  iconBackgroundColor: DalmColors.primaryAction,
                                  title: '카메라로 촬영하기',
                                  description: '지금 마주한 장면을 바로 남겨요.',
                                  onPressed: _isChoosingSource
                                      ? null
                                      : () => _runSourceAction(
                                          () => _openCamera(context, ref),
                                        ),
                                ),
                                const SizedBox(height: 12),
                                PhotoSourceActionCard(
                                  icon: Icons.photo_outlined,
                                  iconBackgroundColor:
                                      DalmColors.secondaryAction,
                                  title: '앨범에서 선택하기',
                                  description: '최근 사진에서 한 장을 골라요.',
                                  onPressed: _isChoosingSource
                                      ? null
                                      : () => _runSourceAction(
                                          () => _openGallery(context, ref),
                                        ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 40),
                          Text(
                            '사진은 공개 피드에 게시되지 않아요.',
                            style: DalmTypography.caption.copyWith(
                              fontSize: 9,
                              height: 1.2,
                              color: DalmColors.textWarm,
                            ),
                          ),
                          const SizedBox(height: 90),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          PhotoLostDataRecovery(
            onRecovered: (path) => widget.onPhotoSelected?.call(path),
            onFailed: () =>
                _showMessage(context, '선택했던 사진을 복구하지 못했어요. 다시 선택해 주세요.'),
          ),
        ],
      ),
    );
  }
}
