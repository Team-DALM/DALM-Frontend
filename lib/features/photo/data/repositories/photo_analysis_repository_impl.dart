import 'dart:async';

import '../../domain/entities/photo_analysis_progress.dart';
import '../../domain/entities/photo_upload_status.dart';
import '../../domain/repositories/photo_analysis_repository.dart';
import '../datasources/photo_analysis_remote_data_source.dart';

/// 최종 검사 상태가 나올 때까지 사진 상태를 조회한다.
final class PhotoAnalysisRepositoryImpl implements PhotoAnalysisRepository {
  const PhotoAnalysisRepositoryImpl(
    this._remoteDataSource, {
    this.pollInterval = const Duration(seconds: 2),
    this.waitLimit = const Duration(minutes: 2),
    this.stageDuration = const Duration(milliseconds: 900),
  });

  final PhotoAnalysisRemoteDataSource _remoteDataSource;
  final Duration pollInterval;
  final Duration stageDuration;
  final Duration waitLimit;

  static const _visualProgress = [0.16, 0.38, 0.64, 0.86];

  @override
  Future<void> deletePhoto(String photoId) {
    return _remoteDataSource.deletePhoto(photoId);
  }

  @override
  Stream<PhotoAnalysisProgress> watchProgress(String photoId) async* {
    final elapsed = Stopwatch()..start();

    // SEARCHING 또는 REJECTED가 나오면 반복을 끝낸다.
    while (elapsed.elapsed < waitLimit) {
      final photo = await _remoteDataSource
          .getPhoto(photoId)
          .timeout(waitLimit - elapsed.elapsed);

      switch (photo.status) {
        case PhotoUploadStatus.validating:
          // 검사 중이면 화면 상태를 갱신하고 2초 후 다시 조회한다.
          final stage = _stageFor(elapsed.elapsed);
          yield PhotoAnalysisProgress(
            status: PhotoAnalysisStatus.validating,
            progress: _visualProgress[stage],
            activeStep: stage,
          );
          await Future<void>.delayed(pollInterval);
          continue;
        case PhotoUploadStatus.searching:
          yield const PhotoAnalysisProgress(
            status: PhotoAnalysisStatus.searching,
            progress: 1,
            activeStep: 3,
          );
          return;
        case PhotoUploadStatus.rejected:
          yield PhotoAnalysisProgress(
            status: PhotoAnalysisStatus.rejected,
            progress: 1,
            activeStep: 3,
            rejectionCode: photo.rejectionCode,
            rejectionMessage: photo.rejectionMessage,
          );
          return;
        case PhotoUploadStatus.unknown:
          throw const FormatException('지원하지 않는 사진 분석 상태입니다.');
      }
    }
    throw TimeoutException('사진 분석 결과가 아직 준비되지 않았습니다.');
  }

  int _stageFor(Duration elapsed) {
    // 서버가 진행률을 주지 않아 화면 단계만 시간에 맞춰 연출한다.
    if (stageDuration == Duration.zero) return _visualProgress.length - 1;

    final stage = elapsed.inMilliseconds ~/ stageDuration.inMilliseconds;
    return stage >= _visualProgress.length ? _visualProgress.length - 1 : stage;
  }
}
