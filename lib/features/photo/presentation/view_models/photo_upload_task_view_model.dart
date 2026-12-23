import 'dart:async';

import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/features/home/presentation/view_models/home_view_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/photo_upload_providers.dart';
import '../../data/services/photo_temporary_file_manager.dart';
import '../states/photo_upload_failure.dart';
import '../states/photo_upload_task_state.dart';

/// 연결 오류일 때 다시 보내기 전에 기다리는 시간. 길이가 최대 재시도 횟수다.
final photoUploadRetryDelaysProvider = Provider<List<Duration>>(
  (ref) => const [
    Duration(seconds: 1),
    Duration(seconds: 2),
    Duration(seconds: 4),
  ],
);

/// 사진 업로드 작업.
///
/// 분석 화면을 떠나 홈으로 가도 업로드가 이어지고 홈 카드가 진행 상태를
/// 보여 줘야 해서, 화면 수명과 무관하게 앱이 켜져 있는 동안 유지한다
/// (`autoDispose`를 쓰지 않는다).
final photoUploadTaskProvider =
    NotifierProvider<PhotoUploadTaskViewModel, PhotoUploadTaskState>(
      PhotoUploadTaskViewModel.new,
    );

final class PhotoUploadTaskViewModel extends Notifier<PhotoUploadTaskState> {
  /// 새 업로드나 [clear]마다 늘려서, 지난 업로드의 늦은 응답을 버린다.
  int _generation = 0;

  /// 업로드 중에 화면이 닫혀 임시 파일을 이 작업이 맡았는지.
  bool _ownsImage = false;

  /// 지금 이 사진을 보여 주는 화면 수. 나가는 화면이 사라지기 전에 다시 열면
  /// 잠깐 둘이 된다.
  int _openScreens = 0;

  @override
  PhotoUploadTaskState build() => PhotoUploadTaskState.idle;

  /// [imagePath]의 사진을 보낸다. 이미 보내는 중이면 무시한다.
  Future<void> start(String imagePath) async {
    if (state.isActive) return;
    final generation = ++_generation;
    _ownsImage = false;
    final delays = ref.read(photoUploadRetryDelaysProvider);
    final repository = ref.read(photoUploadRepositoryProvider);
    state = PhotoUploadTaskState(
      phase: PhotoUploadTaskPhase.uploading,
      imagePath: imagePath,
      maxRetries: delays.length,
    );

    var retries = 0;
    while (true) {
      try {
        final result = await repository.uploadPhoto(
          imagePath,
          onProgress: (sent, total) => _onProgress(generation, sent, total),
        );
        if (generation != _generation) return;
        state = PhotoUploadTaskState(
          phase: PhotoUploadTaskPhase.succeeded,
          imagePath: imagePath,
          sentFraction: 1,
          maxRetries: delays.length,
          result: result,
        );
        ref.invalidate(homeViewModelProvider);
        if (_ownsImage) {
          _ownsImage = false;
          await PhotoTemporaryFileManager.deleteOwnedFile(imagePath);
        }
        return;
      } on Object catch (error, stackTrace) {
        if (generation != _generation) return;
        if (retries < delays.length && _isRetryable(error)) {
          retries++;
          state = PhotoUploadTaskState(
            phase: PhotoUploadTaskPhase.retrying,
            imagePath: imagePath,
            retryAttempt: retries,
            maxRetries: delays.length,
          );
          await Future<void>.delayed(delays[retries - 1]);
          if (generation != _generation) return;
          continue;
        }
        _logFailure(error, stackTrace);
        state = PhotoUploadTaskState(
          phase: PhotoUploadTaskPhase.failed,
          imagePath: imagePath,
          retryAttempt: retries,
          maxRetries: delays.length,
          failure: PhotoUploadFailure.fromError(error),
        );
        return;
      }
    }
  }

  /// 화면이 닫힐 때 부른다. 이 작업이 사진 파일을 계속 써야 하면 맡고
  /// `true`를 돌려준다. 그때 화면은 파일을 지우지 않는다.
  ///
  /// - 보내는 중: 다 보낸 뒤 이 작업이 지운다.
  /// - 실패: 홈 카드에서 같은 사진으로 다시 시도할 수 있게 남긴다.
  /// - 그사이 새로 연 화면이 있음: 그 화면이 이어서 쓴다.
  bool keepImageAfterScreenCloses() {
    if (_openScreens > 0) _openScreens--;
    if (_openScreens > 0) return true;
    switch (state.phase) {
      case PhotoUploadTaskPhase.uploading || PhotoUploadTaskPhase.retrying:
        _ownsImage = true;
        return true;
      case PhotoUploadTaskPhase.failed:
        return true;
      case PhotoUploadTaskPhase.idle || PhotoUploadTaskPhase.succeeded:
        return false;
    }
  }

  /// 올리는 화면이 열릴 때 부른다. 사진을 보여 주고 결과 화면에 넘기는 동안
  /// 이 작업이 먼저 지우지 않게, 사진 파일을 화면이 맡는다.
  void screenOpened() {
    _openScreens++;
    _ownsImage = false;
  }

  /// 결과를 다른 화면이 넘겨받은 뒤 상태를 비운다.
  void clear() {
    _generation++;
    _ownsImage = false;
    state = PhotoUploadTaskState.idle;
  }

  void _onProgress(int generation, int sent, int total) {
    if (generation != _generation || total <= 0 || !state.isActive) return;
    final fraction = (sent / total).clamp(0.0, 1.0);
    // 1% 단위로만 알려서 화면을 불필요하게 다시 그리지 않는다.
    if ((fraction * 100).floor() == state.sentPercent) return;
    state = state.copyWith(sentFraction: fraction);
  }

  /// 네트워크가 잠시 불안정한 경우만 다시 보낸다.
  ///
  /// 응답 대기 시간 초과(`receiveTimeout`)는 서버가 이미 사진을 받았을 수
  /// 있어 다시 보내면 중복 등록 오류가 나므로 제외한다.
  static bool _isRetryable(Object error) {
    if (error is! NetworkException) return false;
    return switch (error.type) {
      NetworkExceptionType.connectionTimeout ||
      NetworkExceptionType.sendTimeout ||
      NetworkExceptionType.connection => true,
      _ => false,
    };
  }

  static void _logFailure(Object error, StackTrace stackTrace) {
    if (error is NetworkException) {
      debugPrint(
        '[PhotoUpload] failed '
        'type=${error.type.name} '
        'status=${error.statusCode} '
        'code=${error.code} '
        'requestId=${error.requestId} '
        'message=${error.message}',
      );
    } else {
      debugPrint('[PhotoUpload] unexpected error: $error');
    }
    debugPrintStack(stackTrace: stackTrace);
  }
}
