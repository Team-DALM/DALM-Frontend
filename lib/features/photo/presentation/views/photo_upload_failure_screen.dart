import 'dart:io';

import 'package:dalm/core/widgets/dalm_fixed_actions.dart';
import 'package:dalm/features/home/data/providers/home_data_providers.dart';
import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/core/widgets/dalm_button.dart';
import 'package:dalm/features/home/presentation/view_models/home_view_model.dart';
import 'package:dalm/features/photo/data/services/photo_temporary_file_manager.dart';
import 'package:dalm/features/photo/presentation/routes/photo_flow_coordinator.dart';
import 'package:dalm/features/photo/presentation/states/photo_upload_failure.dart';
import 'package:dalm/features/photo/presentation/view_models/photo_upload_view_model.dart';
import 'package:dalm/features/photo/presentation/widgets/upload/photo_upload_failure_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class PhotoUploadFailureScreen extends ConsumerStatefulWidget {
  const PhotoUploadFailureScreen({
    super.key,
    required this.imagePath,
    this.initialFailure = PhotoUploadFailure.unknown,
    this.deleteImageOnDispose = true,
  });

  final String imagePath;
  final PhotoUploadFailure initialFailure;
  final bool deleteImageOnDispose;

  @override
  ConsumerState<PhotoUploadFailureScreen> createState() =>
      _PhotoUploadFailureScreenState();
}

class _PhotoUploadFailureScreenState
    extends ConsumerState<PhotoUploadFailureScreen> {
  late PhotoUploadFailure _failure = widget.initialFailure;
  bool _isRetrying = false;
  late final Future<int> _fileSize = File(widget.imagePath).length();
  bool _transferredImage = false;

  @override
  void dispose() {
    if (widget.deleteImageOnDispose && !_transferredImage) {
      _deleteTemporaryImage();
    }
    super.dispose();
  }

  Future<void> _deleteTemporaryImage() async {
    await PhotoTemporaryFileManager.deleteOwnedFile(widget.imagePath);
  }

  void _goHome() {
    ref.invalidate(homeViewModelProvider);
    context.go(AppRoutes.home);
  }

  Future<void> _retry() async {
    if (_isRetrying) return;
    setState(() => _isRetrying = true);

    var checkingToday = true;
    try {
      final today = await ref.read(homeRemoteDataSourceProvider).getToday();
      if (!mounted) return;
      if (!today.canRegister) {
        _goHome();
        return;
      }
      checkingToday = false;
      // 서버에 오늘 슬롯이 남아 있을 때 기존 크롭 파일로 재시도한다.
      final result = await ref
          .read(photoUploadViewModelProvider)
          .uploadPhoto(widget.imagePath);
      if (!mounted) return;

      // 등록에 성공하면 새 photoId로 분석 상태 확인을 시작한다.
      _transferredImage = true;
      ref.invalidate(homeViewModelProvider);
      PhotoFlowCoordinator.openAnalysis(
        context,
        imagePath: widget.imagePath,
        uploadResult: result,
      );
    } on Object catch (error) {
      if (!mounted) return;
      final failure = PhotoUploadFailure.fromError(error);
      if (checkingToday && failure.recovery != PhotoUploadRecovery.login) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('오늘 등록 여부를 확인하지 못해 재전송하지 않았어요. 잠시 후 다시 시도해 주세요.'),
            ),
          );
        return;
      }
      if (failure.message == _failure.message) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('다시 시도했지만 등록을 확인하지 못했어요.')),
          );
      }
      _failure = failure;
    } finally {
      if (mounted) setState(() => _isRetrying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final recovery = _failure.recovery;
    final retry = recovery == PhotoUploadRecovery.retry;
    final onRecover = switch (recovery) {
      PhotoUploadRecovery.retry => _retry,
      PhotoUploadRecovery.choosePhoto => () => context.go(
        AppRoutes.photoUpload,
      ),
      PhotoUploadRecovery.home => _goHome,
      PhotoUploadRecovery.login => () => context.go(AppRoutes.login),
    };

    return PopScope(
      canPop: !_isRetrying,
      child: Scaffold(
        backgroundColor: DalmColors.background,
        appBar: const DalmAppBar(
          title: '사진 등록',
          showBackButton: true,
          leadingWidth: 44,
          dividerIndent: 20,
        ),
        body: SafeArea(
          top: false,
          child: DalmFixedActions(
            body: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
              child: Column(
                children: [
                  // 보내려던 사진을 가운데 크게 두고, 그 위에 상태를 올린다.
                  PhotoUploadFailureImage(
                    imagePath: widget.imagePath,
                    width: 176,
                    icon: retry
                        ? Icons.sync_problem_rounded
                        : Icons.image_not_supported_outlined,
                    iconColor: retry
                        ? DalmColors.statusCautionForeground
                        : DalmColors.statusErrorForeground,
                  ),
                  if (_failure.showFileSize)
                    FutureBuilder<int>(
                      future: _fileSize,
                      builder: (context, snapshot) {
                        final bytes = snapshot.data;
                        if (bytes == null) return const SizedBox.shrink();
                        final size = bytes < 1000000
                            ? '${(bytes / 1000).ceil()} KB'
                            : '${(bytes / 1000000).toStringAsFixed(1)} MB';
                        return Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(
                            '사진 용량 $size',
                            style: DalmTypography.caption.copyWith(
                              fontSize: 13,
                              color: DalmColors.textSecondary,
                            ),
                          ),
                        );
                      },
                    ),
                  const SizedBox(height: 28),
                  Text(
                    retry ? '아직 보내지 못했어요' : '이 사진은 올릴 수 없어요',
                    textAlign: TextAlign.center,
                    style: DalmTypography.serifHeadline,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _keepWords(_failure.message),
                    semanticsLabel: _failure.message,
                    textAlign: TextAlign.center,
                    style: DalmTypography.body.copyWith(
                      fontSize: 15,
                      height: 1.6,
                      color: DalmColors.textSecondary,
                    ),
                  ),
                  if (retry) ...[
                    const SizedBox(height: 18),
                    // 다시 보내도 두 번 올라가지 않는다는 것만 짧게 알린다.
                    Text(
                      '다시 시도하면 오늘 등록됐는지부터 확인해요.',
                      textAlign: TextAlign.center,
                      style: DalmTypography.caption.copyWith(
                        fontSize: 13,
                        height: 1.5,
                        color: DalmColors.textDisabled,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              DalmButton(
                label: recovery.label,
                onPressed: onRecover,
                isLoading: _isRetrying,
                fontSize: 15,
              ),
              if (recovery != PhotoUploadRecovery.home) ...[
                const SizedBox(height: 8),
                DalmTextAction(
                  label: '나중에',
                  color: DalmColors.textSecondary,
                  onPressed: _isRetrying ? null : _goHome,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 가운데 정렬 안내가 낱말 중간에서 끊기지 않게, 문장마다 줄을 바꾸고
/// 낱말 안 글자 사이에는 줄바꿈하지 않는 공백을 넣는다.
String _keepWords(String text) => text
    .replaceAll('. ', '.\n')
    .split('\n')
    .map(
      (line) => line
          .split(' ')
          .map((word) => word.characters.join('\u2060'))
          .join(' '),
    )
    .join('\n');
