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
import 'package:dalm/features/photo/presentation/states/photo_upload_failure.dart';
import 'package:dalm/features/photo/presentation/states/photo_upload_task_state.dart';
import 'package:dalm/features/photo/presentation/view_models/photo_upload_task_view_model.dart';
import 'package:dalm/features/photo/presentation/widgets/analysis/photo_analysis_image.dart';
import 'package:dalm/features/photo/presentation/widgets/analysis/photo_analysis_steps.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PhotoAnalysisScreen extends ConsumerStatefulWidget {
  /// 이미 등록된 사진([photoId])의 분석을 기다린다.
  const PhotoAnalysisScreen({
    super.key,
    required String this.imagePath,
    required String this.photoId,
    this.deleteImageOnDispose = true,
  });

  /// 화면 밖 업로드 작업([photoUploadTaskProvider])의 사진을 올리고,
  /// 다 올라가면 이어서 분석을 기다린다.
  const PhotoAnalysisScreen.uploading({super.key})
    : imagePath = null,
      photoId = null,
      deleteImageOnDispose = true;

  final String? imagePath;
  final String? photoId;
  final bool deleteImageOnDispose;

  @override
  ConsumerState<PhotoAnalysisScreen> createState() =>
      _PhotoAnalysisScreenState();
}

class _PhotoAnalysisScreenState extends ConsumerState<PhotoAnalysisScreen>
    with TickerProviderStateMixin {
  /// 결과가 오면 남은 단계를 채우는 시간.
  static const _finishDuration = Duration(milliseconds: 600);

  /// 이 시간이 지나면 홈에서 기다려도 된다고 눈에 띄게 알린다.
  static const _slowAfter = Duration(seconds: 10);

  late final _finishAnimation = AnimationController(
    vsync: this,
    duration: _finishDuration,
  )..addStatusListener(_onFinishStatus);

  /// 시간을 모르는 검증 구간에서 현재 단계 점을 은은하게 깜빡인다.
  late final _pulseAnimation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
    lowerBound: 0.35,
    value: 1,
  );

  /// 화면이 닫힐 때(dispose)는 ref를 쓸 수 없어서 미리 잡아 둔다.
  late final PhotoUploadTaskViewModel _uploadTask;
  late String _imagePath;
  String? _photoId;
  Timer? _slowTimer;
  bool _slow = false;
  bool _transferredImage = false;
  bool _openedResult = false;

  bool get _isUploading => _photoId == null;

  /// 뒤로 나가는 움직임 중에도 화면은 잠깐 살아 있다. 그때 다음 화면을 열면
  /// 아래의 홈이 바뀌므로, 맨 위에 있을 때만 연다.
  bool get _isCurrent => ModalRoute.of(context)?.isCurrent ?? true;

  @override
  void initState() {
    super.initState();
    _uploadTask = ref.read(photoUploadTaskProvider.notifier);
    if (widget.photoId == null) _uploadTask.screenOpened();
    _photoId = widget.photoId;
    _imagePath =
        widget.imagePath ?? ref.read(photoUploadTaskProvider).imagePath ?? '';
    _slowTimer = Timer(_slowAfter, () {
      if (mounted) setState(() => _slow = true);
    });
  }

  /// 화면이 뜨기 전이나 다른 화면에 가려진 동안 이미 끝났을 수 있어,
  /// 맨 위에 올 때마다 온 결과를 확인한다.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isCurrent) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_isCurrent) return;
      if (_isUploading) _onUploadTask(ref.read(photoUploadTaskProvider));
      _onFinishStatus(_finishAnimation.status);
    });
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    _finishAnimation.dispose();
    _pulseAnimation.dispose();
    // 올리는 중에 나가면 업로드 작업이 사진 파일을 맡는다.
    final keptByUpload =
        widget.photoId == null && _uploadTask.keepImageAfterScreenCloses();
    if (widget.deleteImageOnDispose && !_transferredImage && !keptByUpload) {
      _deleteTemporaryImage();
    }
    super.dispose();
  }

  Future<void> _deleteTemporaryImage() async {
    await PhotoTemporaryFileManager.deleteOwnedFile(_imagePath);
  }

  /// 검증을 기다리는 동안만 깜빡인다. 동작 줄이기 설정이면 깜빡이지 않는다.
  void _syncPulse({required bool waitingForResult}) {
    final shouldPulse =
        waitingForResult &&
        _finishAnimation.value == 0 &&
        !_finishAnimation.isAnimating &&
        !MediaQuery.disableAnimationsOf(context);
    if (shouldPulse == _pulseAnimation.isAnimating) return;
    if (shouldPulse) {
      _pulseAnimation.repeat(reverse: true);
    } else {
      _pulseAnimation
        ..stop()
        ..value = 1;
    }
  }

  void _onUploadTask(PhotoUploadTaskState task) {
    if (!_isUploading || _openedResult) return;
    switch (task.phase) {
      case PhotoUploadTaskPhase.succeeded:
        setState(() => _photoId = task.result!.photoId);
      case PhotoUploadTaskPhase.failed:
        if (!_isCurrent) return;
        // 다시 보낼 수 없거나 재시도도 실패하면 같은 사진으로 실패 화면을 연다.
        _openedResult = true;
        _transferredImage = true;
        PhotoFlowCoordinator.openUploadFailure(
          context,
          imagePath: _imagePath,
          failure: task.failure ?? PhotoUploadFailure.unknown,
        );
        _uploadTask.clear();
      case PhotoUploadTaskPhase.idle ||
          PhotoUploadTaskPhase.uploading ||
          PhotoUploadTaskPhase.retrying:
        break;
    }
  }

  void _onFinishStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    final photoId = _photoId;
    if (photoId == null) return;
    _openResultIfReady(
      ref.read(photoAnalysisProgressProvider(photoId)).asData?.value,
    );
  }

  void _onProgress(PhotoAnalysisProgress? progress) {
    if (progress != null && progress.isComplete) _finishSteps();
    _openResultIfReady(progress);
  }

  /// 결과가 나오면 남은 단계를 짧게 채운다. 동작 줄이기 설정이면 바로 채운다.
  void _finishSteps() {
    final animation = _finishAnimation;
    if (animation.isCompleted || animation.isAnimating) return;
    _pulseAnimation
      ..stop()
      ..value = 1;

    if (MediaQuery.disableAnimationsOf(context)) {
      animation.value = animation.upperBound;
      return;
    }
    animation.animateTo(animation.upperBound, curve: Curves.easeOutCubic);
  }

  void _openResultIfReady(PhotoAnalysisProgress? progress) {
    final photoId = _photoId;
    if (!_finishAnimation.isCompleted ||
        photoId == null ||
        progress == null ||
        !progress.isComplete ||
        _openedResult ||
        !_isCurrent) {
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
      imagePath: _imagePath,
      photoId: photoId,
    );
    _transferredImage = _openedResult && !goesHome;
    if (_openedResult) {
      _playResultHaptic(progress.status);
      if (widget.photoId == null) _uploadTask.clear();
    }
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

  /// 홈에서 기다리기. 올리기와 상태 확인은 화면 밖에서 이어진다.
  void _waitOnHome() {
    ref.invalidate(homeViewModelProvider);
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    PhotoUploadTaskState? task;
    if (_isUploading) {
      ref.listen(photoUploadTaskProvider, (_, next) => _onUploadTask(next));
      task = ref.watch(photoUploadTaskProvider);
      _syncPulse(waitingForResult: false);
    }

    final photoId = _photoId;
    if (photoId != null) {
      final provider = photoAnalysisProgressProvider(photoId);
      ref.listen(provider, (_, next) => _onProgress(next.asData?.value));

      final error = ref.watch(provider).error;
      _syncPulse(waitingForResult: error == null);
      if (error != null) {
        return _PhotoAnalysisErrorView(
          waiting: error is TimeoutException,
          onHome: () {
            ref.invalidate(homeViewModelProvider);
            context.go(AppRoutes.home);
          },
          onRetry: () {
            _finishAnimation.reset();
            ref.invalidate(provider);
          },
        );
      }
    }

    final retrying = task?.phase == PhotoUploadTaskPhase.retrying;
    // 다시 보내기를 기다리는 동안은 보낸 양이 없으니 도는 표시를 보여 준다.
    final uploadPercent = task == null || (retrying && task.sentFraction == 0)
        ? null
        : task.sentPercent;
    final headline = _isUploading
        ? l10n.photoAnalysisUploadingHeadline
        : l10n.photoAnalysisHeadline;
    final subtitle = retrying
        ? l10n.photoAnalysisUploadRetrying(task!.retryAttempt, task.maxRetries)
        : _slow
        ? l10n.photoAnalysisSlowNotice
        : _isUploading
        ? l10n.photoAnalysisUploadingSubtitle(task?.sentPercent ?? 0)
        : l10n.photoAnalysisSubtitle;

    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: l10n.photoAnalysisTitle,
        showBackButton: true,
        leadingWidth: 44,
        dividerIndent: 20,
      ),
      body: SafeArea(
        top: false,
        // 홈에서 기다리기는 화면 아래에 고정해 늘 보이게 한다.
        child: DalmFixedActions(
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 32, 20, 16),
            // 사진만 가운데 두고, 글은 다른 화면처럼 왼쪽에 맞춘다.
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: PhotoAnalysisImage(
                    width: 280,
                    imagePath: _imagePath,
                    uploadPercent: uploadPercent,
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  headline,
                  style: DalmTypography.title.copyWith(
                    fontSize: 18,
                    height: 1.35,
                    color: DalmColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  key: const Key('photoAnalysisSubtitle'),
                  style: DalmTypography.caption.copyWith(
                    fontSize: 12,
                    color: retrying || _slow
                        ? DalmColors.statusCautionForeground
                        : DalmColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 38),
                AnimatedBuilder(
                  animation: Listenable.merge([
                    _finishAnimation,
                    _pulseAnimation,
                  ]),
                  builder: (context, _) {
                    // 올리기 구간만 실제로 보낸 비율로 채우고, 검증 구간은
                    // 시간을 모르므로 채우지 않고 현재 점만 깜빡인다.
                    final position = _isUploading
                        ? (task?.sentFraction ?? 0).clamp(0.0, 0.999)
                        : 1 +
                              (PhotoAnalysisSteps.stepCount - 2) *
                                  _finishAnimation.value;
                    return PhotoAnalysisSteps(
                      position: position,
                      activeOpacity: _isUploading || _finishAnimation.value > 0
                          ? 1
                          : _pulseAnimation.value,
                    );
                  },
                ),
              ],
            ),
          ),
          actions: [
            if (!_isUploading)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  l10n.photoAnalysisContinuesNote,
                  style: DalmTypography.caption.copyWith(
                    fontSize: 12,
                    color: DalmColors.textSecondary,
                  ),
                ),
              ),
            if (_slow)
              DalmButton(
                key: const Key('photoAnalysisWaitOnHome'),
                label: l10n.photoAnalysisWaitOnHome,
                variant: DalmButtonVariant.secondary,
                onPressed: _waitOnHome,
              )
            else
              DalmTextAction(
                key: const Key('photoAnalysisWaitOnHome'),
                label: l10n.photoAnalysisWaitOnHome,
                onPressed: _waitOnHome,
              ),
          ],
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
