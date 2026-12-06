import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/features/photo/data/providers/photo_analysis_providers.dart';
import 'package:dalm/features/photo/data/services/photo_temporary_file_manager.dart';
import 'package:dalm/features/photo/domain/entities/photo_analysis_progress.dart';
import 'package:dalm/features/photo/presentation/routes/photo_flow_coordinator.dart';
import 'package:dalm/features/photo/presentation/widgets/analysis/photo_analysis_image.dart';
import 'package:dalm/features/photo/presentation/widgets/analysis/photo_analysis_steps.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PhotoAnalysisScreen extends ConsumerStatefulWidget {
  const PhotoAnalysisScreen({
    super.key,
    required this.imagePath,
    required this.photoId,
    this.deleteImageOnDispose = true,
  });

  final String imagePath;
  final String photoId;
  final bool deleteImageOnDispose;

  @override
  ConsumerState<PhotoAnalysisScreen> createState() =>
      _PhotoAnalysisScreenState();
}

class _PhotoAnalysisScreenState extends ConsumerState<PhotoAnalysisScreen>
    with SingleTickerProviderStateMixin {
  late final _analysisAnimation = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  )..addStatusListener(_onAnimationStatus);
  bool _transferredImage = false;

  @override
  void initState() {
    super.initState();
    _analysisAnimation.forward();
  }

  @override
  void dispose() {
    _analysisAnimation.dispose();
    if (widget.deleteImageOnDispose && !_transferredImage) {
      _deleteTemporaryImage();
    }
    super.dispose();
  }

  Future<void> _deleteTemporaryImage() async {
    await PhotoTemporaryFileManager.deleteOwnedFile(widget.imagePath);
  }

  void _onAnimationStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;

    _openResultIfReady(
      ref.read(photoAnalysisProgressProvider(widget.photoId)).asData?.value,
    );
  }

  void _openResultIfReady(PhotoAnalysisProgress? progress) {
    if (!_analysisAnimation.isCompleted ||
        progress == null ||
        !progress.isComplete ||
        _transferredImage) {
      return;
    }

    _transferredImage = PhotoFlowCoordinator.openAnalysisResult(
      context,
      progress: progress,
      imagePath: widget.imagePath,
      photoId: widget.photoId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = photoAnalysisProgressProvider(widget.photoId);
    ref.listen(provider, (_, next) => _openResultIfReady(next.asData?.value));

    if (ref.watch(provider).hasError) {
      return _PhotoAnalysisErrorView(
        onRetry: () {
          _analysisAnimation.forward(from: 0);
          ref.invalidate(provider);
        },
      );
    }

    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: '장면을 읽는 중',
        showBackButton: true,
        leadingWidth: 44,
        dividerIndent: 20,
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            const imageWidth = 280.0;

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 60).clamp(
                    0,
                    double.infinity,
                  ),
                ),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      PhotoAnalysisImage(
                        width: imageWidth,
                        imagePath: widget.imagePath,
                      ),
                      const SizedBox(height: 30),
                      Text(
                        '사진 속 빛과 구도를 읽고 있어요.',
                        textAlign: TextAlign.center,
                        style: DalmTypography.serifHeadline.copyWith(
                          fontSize: 18,
                          color: DalmColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        '잠시만 기다리면 오늘의 탐색이 시작돼요.',
                        textAlign: TextAlign.center,
                        style: DalmTypography.caption.copyWith(
                          fontSize: 10,
                          color: DalmColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 38),
                      PhotoAnalysisSteps(progress: _analysisAnimation),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.only(top: 60, bottom: 18),
                        child: Text(
                          '앱을 닫아도 업로드는 계속 진행돼요.',
                          style: DalmTypography.caption.copyWith(
                            fontSize: 10,
                            color: DalmColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PhotoAnalysisErrorView extends StatelessWidget {
  const _PhotoAnalysisErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: const DalmAppBar(
        title: '사진 상태 확인',
        showBackButton: true,
        leadingWidth: 44,
        dividerIndent: 20,
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.cloud_off_outlined,
                  size: 48,
                  color: DalmColors.textSecondary,
                ),
                const SizedBox(height: 20),
                Text(
                  '사진 상태를 확인하지 못했어요.',
                  textAlign: TextAlign.center,
                  style: DalmTypography.serifHeadline.copyWith(fontSize: 20),
                ),
                const SizedBox(height: 10),
                Text(
                  '사진은 이미 접수되었을 수 있어요.\n새로 업로드하지 말고 상태를 다시 확인해 주세요.',
                  textAlign: TextAlign.center,
                  style: DalmTypography.caption.copyWith(
                    fontSize: 13,
                    color: DalmColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: onRetry,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(180, 48),
                    backgroundColor: DalmColors.primaryAction,
                  ),
                  child: const Text('다시 확인하기'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
