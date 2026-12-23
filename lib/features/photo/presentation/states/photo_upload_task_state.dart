import 'package:dalm/features/photo/domain/entities/photo_upload_result.dart';

import 'photo_upload_failure.dart';

enum PhotoUploadTaskPhase {
  /// 올리는 사진이 없다.
  idle,

  /// 사진을 보내는 중이다.
  uploading,

  /// 연결 오류로 잠시 기다렸다가 다시 보내는 중이다.
  retrying,

  /// 서버가 사진을 받았다. [PhotoUploadTaskState.result]가 있다.
  succeeded,

  /// 다시 보내도 실패했거나 다시 보낼 수 없는 오류다.
  failed,
}

/// 화면 밖에서 이어지는 사진 업로드의 상태.
final class PhotoUploadTaskState {
  const PhotoUploadTaskState({
    required this.phase,
    this.imagePath,
    this.sentFraction = 0,
    this.retryAttempt = 0,
    this.maxRetries = 0,
    this.result,
    this.failure,
  });

  static const idle = PhotoUploadTaskState(phase: PhotoUploadTaskPhase.idle);

  final PhotoUploadTaskPhase phase;
  final String? imagePath;

  /// 이번 시도에서 보낸 비율(0~1).
  final double sentFraction;

  /// 몇 번째 재시도인지(1부터). 재시도 전이면 0.
  final int retryAttempt;
  final int maxRetries;
  final PhotoUploadResult? result;
  final PhotoUploadFailure? failure;

  /// 아직 보내는 중인지. 재시도를 기다리는 동안도 포함한다.
  bool get isActive =>
      phase == PhotoUploadTaskPhase.uploading ||
      phase == PhotoUploadTaskPhase.retrying;

  int get sentPercent => (sentFraction * 100).floor().clamp(0, 100);

  PhotoUploadTaskState copyWith({double? sentFraction}) {
    return PhotoUploadTaskState(
      phase: phase,
      imagePath: imagePath,
      sentFraction: sentFraction ?? this.sentFraction,
      retryAttempt: retryAttempt,
      maxRetries: maxRetries,
      result: result,
      failure: failure,
    );
  }
}
