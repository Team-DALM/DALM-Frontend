import 'package:dalm/core/widgets/dalm_fixed_actions.dart';
import 'package:dalm/features/home/presentation/view_models/home_view_model.dart';
import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/core/widgets/dalm_button.dart';
import 'package:dalm/features/photo/data/providers/photo_analysis_providers.dart';
import 'package:dalm/features/photo/data/services/photo_temporary_file_manager.dart';
import 'package:dalm/features/photo/presentation/widgets/analysis/photo_rejected_image.dart';
import 'package:dalm/features/photo/presentation/widgets/analysis/photo_rejection_reasons.dart';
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
          const SnackBar(content: Text('사진을 삭제하지 못했어요. 다시 시도해 주세요.')),
        );
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final validationFailed = widget.rejectionCode == 'VALIDATION_FAILED';
    return PopScope(
      canPop: !_isDeleting,
      child: Scaffold(
        backgroundColor: DalmColors.background,
        appBar: DalmAppBar(
          title: validationFailed ? '사진 검증 오류' : '사진을 다시 골라주세요',
          showBackButton: true,
          leadingWidth: 44,
          dividerIndent: 20,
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
                    validationFailed ? '사진을 확인하지 못했어요.' : '장면을 충분히 읽지 못했어요.',
                    style: DalmTypography.title.copyWith(
                      fontSize: 20,
                      height: 1.35,
                      color: DalmColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    validationFailed
                        ? '사진은 전송됐지만 검증을 마치지 못했어요. 잠시 후 오늘 화면에서 같은 사진을 다시 등록해 보세요.'
                        : widget.rejectionMessage ??
                              '사진 검증 기준을 충족하지 못했어요.\n다른 사진을 선택해 주세요.',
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
                    Text(
                      '거절된 사진과 AI 분석 정보는 서버에 저장되지 않아요.',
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
                label: validationFailed ? '잠시 후 다시 시도하기' : '다른 사진 선택하기',
                onPressed: () => _deleteAndGo(
                  validationFailed ? AppRoutes.home : AppRoutes.photoUpload,
                ),
                isLoading: _isDeleting,
              ),
              if (!validationFailed) ...[
                const SizedBox(height: 8),
                DalmTextAction(
                  label: '오늘은 나중에 남기기',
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
