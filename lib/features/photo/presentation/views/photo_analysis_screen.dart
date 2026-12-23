import 'dart:async';

import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/features/home/presentation/view_models/home_view_model.dart';
import 'package:go_router/go_router.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/core/widgets/dalm_button.dart';
import 'package:dalm/core/widgets/dalm_fixed_actions.dart';
import 'package:dalm/features/photo/data/providers/photo_analysis_providers.dart';
import 'package:dalm/features/photo/data/services/photo_temporary_file_manager.dart';
import 'package:dalm/features/photo/domain/entities/photo_analysis_progress.dart';
import 'package:dalm/features/photo/presentation/routes/photo_flow_coordinator.dart';
import 'package:dalm/features/photo/presentation/widgets/analysis/photo_analysis_image.dart';
import 'package:dalm/features/photo/presentation/widgets/analysis/photo_analysis_steps.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  static const _analysisDuration = Duration(seconds: 5);

  /// 서버가 먼저 끝났을 때 남은 단계를 채우는 시간.
  static const _finishDuration = Duration(milliseconds: 600);

  late final _analysisAnimation = AnimationController(
    vsync: this,
    duration: _analysisDuration,
  )..addStatusListener(_onAnimationStatus);
  bool _transferredImage = false;
  bool _openedResult = false;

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

  void _onProgress(PhotoAnalysisProgress? progress) {
    if (progress != null && progress.isComplete) _finishSteps();
    _openResultIfReady(progress);
  }

  /// 결과가 이미 나왔으면 남은 단계를 짧게 채운다. 동작 줄이기 설정이면 바로 채운다.
  void _finishSteps() {
    final animation = _analysisAnimation;
    if (animation.isCompleted || !animation.isAnimating) return;

    if (MediaQuery.disableAnimationsOf(context)) {
      animation.value = animation.upperBound;
      return;
    }

    final remaining = _analysisDuration * (1 - animation.value);
    if (remaining <= _finishDuration) return;
    animation.animateTo(
      animation.upperBound,
      duration: _finishDuration,
      curve: Curves.easeOutCubic,
    );
  }

  void _openResultIfReady(PhotoAnalysisProgress? progress) {
    if (!_analysisAnimation.isCompleted ||
        progress == null ||
        !progress.isComplete ||
        _openedResult) {
      return;
    }

    final goesHome = switch (progress.status) {
      PhotoAnalysisStatus.matched ||
      PhotoAnalysisStatus.expired ||
      PhotoAnalysisStatus.deleted => true,
      _ => false,
    };
    if (goesHome) ref.invalidate(homeViewModelProvider);
    _openedResult = PhotoFlowCoordinator.openAnalysisResult(
      context,
      progress: progress,
      imagePath: widget.imagePath,
      photoId: widget.photoId,
    );
    _transferredImage = _openedResult && !goesHome;
    if (_openedResult) _playResultHaptic(progress.status);
  }

  /// 결과 화면으로 넘어갈 때 손끝으로도 알려 준다.
  void _playResultHaptic(PhotoAnalysisStatus status) {
    switch (status) {
      case PhotoAnalysisStatus.searching || PhotoAnalysisStatus.matched:
        HapticFeedback.lightImpact();
      case PhotoAnalysisStatus.rejected:
        HapticFeedback.heavyImpact();
      case PhotoAnalysisStatus.validating ||
          PhotoAnalysisStatus.expired ||
          PhotoAnalysisStatus.deleted:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = photoAnalysisProgressProvider(widget.photoId);
    ref.listen(provider, (_, next) => _onProgress(next.asData?.value));

    final error = ref.watch(provider).error;
    if (error != null) {
      return _PhotoAnalysisErrorView(
        waiting: error is TimeoutException,
        onHome: () {
          ref.invalidate(homeViewModelProvider);
          context.go(AppRoutes.home);
        },
        onRetry: () {
          _analysisAnimation.forward(from: 0);
          ref.invalidate(provider);
        },
      );
    }

    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: context.l10n.photoAnalysisTitle,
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
              padding: const EdgeInsets.fromLTRB(20, 32, 20, 28),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 60).clamp(
                    0,
                    double.infinity,
                  ),
                ),
                child: IntrinsicHeight(
                  // 사진만 가운데 두고, 글은 다른 화면처럼 왼쪽에 맞춘다.
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: PhotoAnalysisImage(
                          width: imageWidth,
                          imagePath: widget.imagePath,
                        ),
                      ),
                      const SizedBox(height: 30),
                      Text(
                        context.l10n.photoAnalysisHeadline,
                        style: DalmTypography.title.copyWith(
                          fontSize: 18,
                          height: 1.35,
                          color: DalmColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        context.l10n.photoAnalysisSubtitle,
                        style: DalmTypography.caption.copyWith(
                          fontSize: 12,
                          color: DalmColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 38),
                      PhotoAnalysisSteps(progress: _analysisAnimation),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.only(top: 60, bottom: 18),
                        child: Text(
                          context.l10n.photoAnalysisContinuesNote,
                          style: DalmTypography.caption.copyWith(
                            fontSize: 12,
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
  const _PhotoAnalysisErrorView({
    required this.waiting,
    required this.onHome,
    required this.onRetry,
  });

  final bool waiting;
  final VoidCallback onHome;

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: l10n.photoAnalysisStatusTitle,
        showBackButton: true,
        leadingWidth: 44,
        dividerIndent: 20,
      ),
      body: SafeArea(
        top: false,
        // 아이콘과 글을 가운데 두고, 버튼은 아래에 꽉 채운다.
        child: DalmFixedActions(
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 고치기 전에 쓰던 구름 아이콘을 글 위에 둔다.
                  const Icon(
                    Icons.cloud_off_outlined,
                    size: 52,
                    color: DalmColors.textSecondary,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    waiting
                        ? l10n.photoAnalysisStatusWaitingHeadline
                        : l10n.photoAnalysisStatusFailedHeadline,
                    textAlign: TextAlign.center,
                    style: DalmTypography.body.copyWith(
                      fontSize: 18,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                      color: DalmColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // 낱말 가운데서 끊기지 않게 뜻이 나뉘는 곳에서 직접 줄을 바꾼다.
                  Text(
                    waiting
                        ? l10n.photoAnalysisStatusWaitingBody
                        : l10n.photoAnalysisStatusFailedBody,
                    textAlign: TextAlign.center,
                    style: DalmTypography.body.copyWith(
                      fontSize: 15,
                      height: 1.6,
                      color: DalmColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            DalmButton(
              label: l10n.photoAnalysisStatusRecheck,
              onPressed: onRetry,
            ),
            const SizedBox(height: 8),
            DalmTextAction(
              label: l10n.photoBackToTodayScreen,
              onPressed: onHome,
            ),
          ],
        ),
      ),
    );
  }
}
