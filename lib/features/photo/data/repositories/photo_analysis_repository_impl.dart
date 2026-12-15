import 'dart:async';

import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/l10n/l10n.dart';

import '../dtos/photo_analysis_progress_dto.dart';
import '../dtos/photo_detail_dto.dart';

import '../../domain/entities/photo_analysis_progress.dart';
import '../../domain/entities/photo_upload_status.dart';
import '../../domain/repositories/photo_analysis_repository.dart';
import '../datasources/photo_analysis_remote_data_source.dart';

/// 분석이 끝날 때까지 사진 상태와 서버 분석 단계를 조회한다.
///
/// 서버 단계는 검증 → 특징 추출 순서다. 화면의 네 단계 중 앞 둘은 검증 중에,
/// 뒤 둘은 특징 추출 중에 시간에 맞춰 채운다. 서버 단계를 알 수 없으면
/// (기록 없음, 조회 실패) 예전처럼 네 단계를 시간에만 맞춰 채운다.
final class PhotoAnalysisRepositoryImpl implements PhotoAnalysisRepository {
  const PhotoAnalysisRepositoryImpl(
    this._remoteDataSource, {
    this.pollInterval = const Duration(seconds: 2),
    this.waitLimit = const Duration(minutes: 3),
    this.stageDuration = const Duration(milliseconds: 900),
    this.extractionWaitLimit = const Duration(seconds: 20),
  });

  final PhotoAnalysisRemoteDataSource _remoteDataSource;
  final Duration pollInterval;
  final Duration stageDuration;
  final Duration waitLimit;

  /// 검증을 통과한 뒤 특징 추출을 기다리는 최대 시간. 작업이 밀려도 사용자를
  /// 분석 화면에 오래 붙잡지 않도록, 넘으면 탐색이 시작된 것으로 마친다.
  final Duration extractionWaitLimit;

  static const _visualProgress = [0.16, 0.38, 0.64, 0.86];

  @override
  Future<void> deletePhoto(String photoId) {
    return _remoteDataSource.deletePhoto(photoId);
  }

  @override
  Stream<PhotoAnalysisProgress> watchProgress(String photoId) async* {
    final elapsed = Stopwatch()..start();
    // 사진이 검증을 통과해 탐색 상태가 된 시각.
    Duration? searchingSince;

    // 검증을 마쳤거나 사진이 종료 상태이면 폴링을 끝낸다.
    while (elapsed.elapsed < waitLimit) {
      final PhotoDetailDto photo;
      try {
        photo = await _remoteDataSource
            .getPhoto(photoId)
            .timeout(waitLimit - elapsed.elapsed);
      } on NetworkException catch (error) {
        if (error.statusCode != 404 || error.code != 'PHOTO_NOT_FOUND') rethrow;
        yield const PhotoAnalysisProgress(
          status: PhotoAnalysisStatus.deleted,
          progress: 1,
          activeStep: 3,
        );
        return;
      }

      switch (photo.status) {
        case PhotoUploadStatus.validating:
        case PhotoUploadStatus.searching:
          final server = await _serverProgress(photoId);
          if (photo.status == PhotoUploadStatus.searching) {
            searchingSince ??= elapsed.elapsed;
            final waitedTooLong =
                elapsed.elapsed - searchingSince >= extractionWaitLimit;
            // 서버 단계를 모르거나 특징 추출이 끝났으면 탐색을 시작한 것으로 마친다.
            if (server == null ||
                server.isUnknown ||
                server.embeddingFinished ||
                waitedTooLong) {
              yield const PhotoAnalysisProgress(
                status: PhotoAnalysisStatus.searching,
                progress: 1,
                activeStep: 3,
              );
              return;
            }
          }
          // 분석 중이면 화면 상태를 갱신하고 2초 후 다시 조회한다.
          final stage = _stageFor(elapsed.elapsed, server);
          yield PhotoAnalysisProgress(
            status: PhotoAnalysisStatus.validating,
            progress: _visualProgress[stage],
            activeStep: stage,
          );
          await Future<void>.delayed(pollInterval);
          continue;
        case PhotoUploadStatus.matched:
        case PhotoUploadStatus.expired:
        case PhotoUploadStatus.deleted:
          yield PhotoAnalysisProgress(
            status: switch (photo.status) {
              PhotoUploadStatus.matched => PhotoAnalysisStatus.matched,
              PhotoUploadStatus.expired => PhotoAnalysisStatus.expired,
              _ => PhotoAnalysisStatus.deleted,
            },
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
          throw FormatException(
            DalmL10n.current.photoAnalysisErrorUnsupportedStatus,
          );
      }
    }
    throw TimeoutException(DalmL10n.current.photoAnalysisErrorNotReady);
  }

  /// 서버 분석 단계. 조회에 실패해도 분석 화면을 막지 않도록 null로 둔다.
  Future<PhotoAnalysisProgressDto?> _serverProgress(String photoId) async {
    try {
      return await _remoteDataSource.getAnalysisProgress(photoId);
    } on Object {
      return null;
    }
  }

  /// 화면 단계(0~3). 시간에 맞춰 넘기되, 서버 단계를 알면 그 단계의 칸 안에서만
  /// 움직인다: 검증 중에는 0~1, 검증을 통과한 뒤에는 2~3.
  int _stageFor(Duration elapsed, PhotoAnalysisProgressDto? server) {
    final last = _visualProgress.length - 1;
    final (min, max) = switch (server) {
      null => (0, last),
      final s when s.isUnknown => (0, last),
      final s when s.validationPassed => (2, last),
      _ => (0, 1),
    };
    if (stageDuration == Duration.zero) return max;

    final stage = elapsed.inMilliseconds ~/ stageDuration.inMilliseconds;
    return stage.clamp(min, max);
  }
}
