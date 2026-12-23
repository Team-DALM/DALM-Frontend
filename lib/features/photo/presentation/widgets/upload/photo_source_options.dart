import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_word_text.dart';
import 'package:dalm/features/photo/domain/entities/photo_camera_permission_status.dart';
import 'package:dalm/features/photo/presentation/view_models/photo_camera_view_model.dart';
import 'package:dalm/features/photo/presentation/view_models/photo_library_view_model.dart';
import 'package:dalm/features/photo/presentation/widgets/upload/camera_permission_dialog.dart';
import 'package:dalm/features/photo/presentation/widgets/upload/camera_settings_dialog.dart';
import 'package:dalm/features/photo/presentation/widgets/upload/photo_lost_data_recovery.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// 오늘의 사진을 받는 두 가지 방법(카메라, 앨범)과 안내.
///
/// 오늘 탭의 창과 사진 등록 화면이 함께 쓴다. 권한 안내와 오류까지 여기서
/// 처리하고, 사진을 받으면 [onPicked]에 파일 경로만 넘긴다.
class PhotoSourceOptions extends ConsumerStatefulWidget {
  const PhotoSourceOptions({super.key, required this.onPicked});

  final ValueChanged<String> onPicked;

  @override
  ConsumerState<PhotoSourceOptions> createState() => _PhotoSourceOptionsState();
}

class _PhotoSourceOptionsState extends ConsumerState<PhotoSourceOptions> {
  bool _isChoosing = false;

  /// 창 위에 뜨는 안내 띠는 창에 가려지므로, 오류는 이 자리에 글로 적는다.
  String? _error;

  /// 카메라나 앨범이 열려 있는 동안에는 다시 열지 않는다.
  Future<void> _run(Future<void> Function() action) async {
    if (_isChoosing) return;
    setState(() {
      _isChoosing = true;
      _error = null;
    });
    try {
      await action();
    } finally {
      if (mounted) setState(() => _isChoosing = false);
    }
  }

  /// 오류를 적고, 글씨가 커서 화면이 넘치면 맨 아래의 오류가 보이게 끝까지 올린다.
  void _fail(String message) {
    setState(() => _error = message);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final position = Scrollable.maybeOf(context)?.position;
      position?.jumpTo(position.maxScrollExtent);
    });
  }

  Future<void> _openCamera() async {
    final viewModel = ref.read(photoCameraViewModelProvider);
    final PhotoCameraPermissionStatus permission;
    try {
      permission = await viewModel.checkPermission();
    } catch (_) {
      if (mounted) _fail(context.l10n.photoUploadCameraPermissionCheckFailed);
      return;
    }
    if (!mounted) return;

    // 현재 권한 상태에 맞는 촬영 흐름만 실행
    switch (permission) {
      case PhotoCameraPermissionStatus.granted:
        await _handleCamera(await viewModel.takePhoto());
      case PhotoCameraPermissionStatus.permanentlyDenied:
        await _offerSettings(viewModel);
      case PhotoCameraPermissionStatus.restricted:
        _fail(context.l10n.photoUploadCameraPermissionRestricted);
      case PhotoCameraPermissionStatus.denied:
        await _handleCamera(await viewModel.requestPermissionAndTakePhoto());
    }
  }

  Future<void> _handleCamera(PhotoCameraCaptureResult result) async {
    if (!mounted) return;
    final viewModel = ref.read(photoCameraViewModelProvider);
    switch (result.outcome) {
      case PhotoCameraCaptureOutcome.captured:
        widget.onPicked(result.photoPath!);
      case PhotoCameraCaptureOutcome.cancelled:
        return;
      case PhotoCameraCaptureOutcome.permissionDenied:
        var allowed = false;
        await CameraPermissionDialog.show(
          context,
          onAllow: () => allowed = true,
          onDeny: () {},
        );
        if (!allowed || !mounted) return;
        await _handleCamera(await viewModel.requestPermissionAndTakePhoto());
      case PhotoCameraCaptureOutcome.permissionPermanentlyDenied:
        await _offerSettings(viewModel);
      case PhotoCameraCaptureOutcome.permissionRestricted:
        _fail(context.l10n.photoUploadCameraPermissionRestricted);
      case PhotoCameraCaptureOutcome.failed:
        _fail(context.l10n.photoUploadCameraOpenFailed);
    }
  }

  Future<void> _offerSettings(PhotoCameraViewModel viewModel) =>
      CameraSettingsDialog.show(
        context,
        onOpenSettings: () => viewModel.openSettings(),
      );

  Future<void> _openAlbum() async {
    // Photo Picker가 반환한 한 장의 사진 경로를 전달
    final result = await ref.read(photoLibraryViewModelProvider).selectPhoto();
    if (!mounted) return;
    switch (result.outcome) {
      case PhotoLibrarySelectionOutcome.selected:
        widget.onPicked(result.photoPath!);
      case PhotoLibrarySelectionOutcome.cancelled:
        return;
      case PhotoLibrarySelectionOutcome.failed:
        _fail(context.l10n.photoUploadAlbumOpenFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final noteStyle = DalmTypography.body.copyWith(
      fontSize: 13,
      height: 19 / 13,
      color: DalmColors.textWarm,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SourceRow(
          title: l10n.photoUploadCameraTitle,
          iconAsset: 'assets/icons/source_camera.svg',
          onTap: _isChoosing ? null : () => _run(_openCamera),
        ),
        const Divider(height: 0),
        _SourceRow(
          title: l10n.photoUploadAlbumTitle,
          iconAsset: 'assets/icons/source_album.svg',
          onTap: _isChoosing ? null : () => _run(_openAlbum),
        ),
        const SizedBox(height: 10),
        DalmWordText(l10n.photoUploadRatioNote, style: noteStyle),
        DalmWordText(l10n.photoUploadPrivacyNote, style: noteStyle),
        if (_error case final error?) ...[
          const SizedBox(height: 14),
          Semantics(
            liveRegion: true,
            child: DalmWordText(
              error,
              style: noteStyle.copyWith(
                fontWeight: FontWeight.w500,
                color: DalmColors.statusErrorForeground,
              ),
            ),
          ),
        ],
        // 안드로이드에서 카메라나 앨범을 여는 사이 앱이 닫혔으면 받던 사진을 되찾는다.
        PhotoLostDataRecovery(
          onRecovered: widget.onPicked,
          onFailed: () => _fail(l10n.photoUploadLostPhotoRestoreFailed),
        ),
      ],
    );
  }
}

/// 방법 하나. 이름은 왼쪽, 가는 그림은 오른쪽 끝에 둔다.
class _SourceRow extends StatelessWidget {
  const _SourceRow({
    required this.title,
    required this.iconAsset,
    required this.onTap,
  });

  final String title;
  final String iconAsset;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: DalmTypography.body.copyWith(
                    fontSize: 17,
                    height: 1.3,
                    fontWeight: FontWeight.w500,
                    color: DalmColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SvgPicture.asset(iconAsset, width: 24, height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
