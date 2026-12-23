import 'package:dalm/core/widgets/dalm_fixed_actions.dart';
import 'package:dalm/features/home/presentation/view_models/home_view_model.dart';
import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/core/widgets/dalm_button.dart';
import 'package:dalm/core/widgets/dalm_word_text.dart';
import 'package:dalm/features/photo/data/providers/photo_analysis_providers.dart';
import 'package:dalm/features/photo/data/services/photo_temporary_file_manager.dart';
import 'package:dalm/features/photo/presentation/widgets/analysis/photo_rejected_image.dart';
import 'package:dalm/features/photo/presentation/widgets/analysis/photo_rejection_reasons.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class PhotoRejectedScreen extends ConsumerStatefulWidget {
  const PhotoRejectedScreen({
    super.key,
    required this.imagePath,
    required this.photoId,
    this.rejectionCode,
    this.rejectionMessage,
    this.deleteImageOnDispose = true,
  });

  final String imagePath;
  final String photoId;
  final String? rejectionCode;
  final String? rejectionMessage;
  final bool deleteImageOnDispose;

  @override
  ConsumerState<PhotoRejectedScreen> createState() =>
      _PhotoRejectedScreenState();
}

class _PhotoRejectedScreenState extends ConsumerState<PhotoRejectedScreen> {
  bool _isDeleting = false;

  @override
  void dispose() {
    if (widget.deleteImageOnDispose) _deleteTemporaryImage();
    super.dispose();
  }

  Future<void> _deleteTemporaryImage() async {
    await PhotoTemporaryFileManager.deleteOwnedFile(widget.imagePath);
  }

  Future<void> _deleteAndGo(String location) async {
    if (_isDeleting) return;
    setState(() => _isDeleting = true);

    try {
      await ref
          .read(photoAnalysisRepositoryProvider)
          .deletePhoto(widget.photoId);
      if (!mounted) return;
      ref.invalidate(homeViewModelProvider);
      context.go(location);
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: DalmWordText(context.l10n.photoRejectedDeleteFailed),
          ),
        );
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final validationFailed = widget.rejectionCode == 'VALIDATION_FAILED';
    return PopScope(
      canPop: !_isDeleting,
      child: Scaffold(
        backgroundColor: DalmColors.background,
        appBar: DalmAppBar(
          title: validationFailed
              ? l10n.photoRejectedTitleValidationFailed
              : l10n.photoRejectedTitle,
          showBackButton: true,
        ),
        body: SafeArea(
          top: false,
          child: DalmFixedActions(
            // 안내문까지 스크롤 안에 두어 아래 버튼에 내용이 가리지 않게 한다.
            body: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: PhotoRejectedImage(imagePath: widget.imagePath),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    validationFailed
                        ? l10n.photoRejectedHeadlineValidationFailed
                        : l10n.photoRejectedHeadline,
                    style: DalmTypography.title.copyWith(
                      fontSize: 20,
                      height: 1.35,
                      color: DalmColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DalmWordText(
                    validationFailed
                        ? l10n.photoRejectedBodyValidationFailed
                        : widget.rejectionMessage ??
                              l10n.photoRejectedBodyDefault,
                    style: DalmTypography.body.copyWith(
                      fontSize: 15,
                      height: 1.6,
                      color: DalmColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  PhotoRejectionReasons(
                    code: widget.rejectionCode ?? 'UNKNOWN',
                  ),
                  if (!validationFailed) ...[
                    const SizedBox(height: 16),
                    DalmWordText(
                      l10n.photoRejectedNotStoredNote,
                      style: DalmTypography.caption.copyWith(
                        color: DalmColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              DalmButton(
                label: validationFailed
                    ? l10n.photoRejectedRetryLater
                    : l10n.commonChooseAnotherPhoto,
                onPressed: () => _deleteAndGo(
                  validationFailed ? AppRoutes.home : AppRoutes.photoUpload,
                ),
                isLoading: _isDeleting,
              ),
              if (!validationFailed) ...[
                const SizedBox(height: 8),
                DalmTextAction(
                  label: l10n.photoRejectedLeaveForLater,
                  onPressed: _isDeleting
                      ? null
                      : () => _deleteAndGo(AppRoutes.home),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
