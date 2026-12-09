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
            body: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 30, 20, 24),
              child: Column(
                children: [
                  PhotoRejectedImage(imagePath: widget.imagePath),
                  const SizedBox(height: 34),
                  Text(
                    validationFailed ? '사진을 확인하지 못했어요.' : '장면을 충분히 읽지 못했어요.',
                    textAlign: TextAlign.center,
                    style: DalmTypography.serifHeadline.copyWith(fontSize: 23),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    validationFailed
                        ? '잠시 후 다시 등록해 주세요.'
                        : widget.rejectionMessage ??
                              '사진 검증 기준을 충족하지 못했어요.\n다른 사진을 선택해 주세요.',
                    textAlign: TextAlign.center,
                    style: DalmTypography.caption.copyWith(
                      fontSize: 10,
                      color: DalmColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 30),
                  PhotoRejectionReasons(
                    code: widget.rejectionCode ?? 'UNKNOWN',
                  ),
                ],
              ),
            ),
            actions: [
              DalmButton(
                label: validationFailed ? '잠시 후 다시 시도하기' : '다른 사진 선택하기',
                onPressed: () => _deleteAndGo(
                  validationFailed ? AppRoutes.home : AppRoutes.photoUpload,
                ),
                fontSize: 12,
                isLoading: _isDeleting,
              ),
              if (!validationFailed) ...[
                const SizedBox(height: 24),
                TextButton(
                  onPressed: _isDeleting
                      ? null
                      : () => _deleteAndGo(AppRoutes.home),
                  child: Text(
                    '오늘은 나중에 남기기',
                    style: DalmTypography.caption.copyWith(
                      fontSize: 11,
                      color: DalmColors.secondaryAction,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: DalmColors.emotionalAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        '거절된 사진과 AI 분석 정보는 서버에 저장되지 않아요.',
                        style: DalmTypography.caption.copyWith(
                          fontSize: 11,
                          color: DalmColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
