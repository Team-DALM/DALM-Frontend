import 'dart:async';

import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/l10n/l10n.dart';

import '../dtos/photo_analysis_progress_dto.dart';
import '../dtos/photo_detail_dto.dart';

import '../../domain/entities/photo_analysis_progress.dart';
import '../../domain/entities/photo_upload_status.dart';
import '../../domain/repositories/photo_analysis_repository.dart';
import '../datasources/photo_analysis_remote_data_source.dart';

/// 검증이 끝날 때까지 사진 상태와 서버 분석 단계를 조회한다.
///
/// 사용자가 기다릴 이유는 검증 결과(통과 또는 거절)뿐이다. 검증을 통과해
/// 사진이 탐색 상태가 되면 바로 마치고, 특징 추출은 서버에서 이어서 진행한다.
/// 화면의 네 단계 중 앞 둘은 검증 중에 시간에 맞춰 채운다. 서버 단계를 알 수
/// 없으면(기록 없음, 조회 실패) 네 단계를 시간에만 맞춰 채운다.
///
/// [statusSignals]로 사진 푸시가 오면 폴링 주기를 기다리지 않고 바로 다시 조회한다.
final class PhotoAnalysisRepositoryImpl implements PhotoAnalysisRepository {
  const PhotoAnalysisRepositoryImpl(
    this._remoteDataSource, {
    this.pollInterval = const Duration(seconds: 2),
    this.waitLimit = const Duration(minutes: 3),
    this.stageDuration = const Duration(milliseconds: 900),
    this.statusSignals,
  });

  final PhotoAnalysisRemoteDataSource _remoteDataSource;
  final Duration pollInterval;
  final Duration stageDuration;
  final Duration waitLimit;

  /// 상태가 바뀐 사진 id(푸시). 오면 다음 조회를 앞당긴다.
  final Stream<String>? statusSignals;

  static const _visualProgress = [0.16, 0.38, 0.64, 0.86];

  @override
  Future<void> deletePhoto(String photoId) {
    return _remoteDataSource.deletePhoto(photoId);
  }

  @override
  Stream<PhotoAnalysisProgress> watchProgress(String photoId) async* {
    final elapsed = Stopwatch()..start();
    final wake = _PollWake(statusSignals, photoId);

    try {
      yield* _poll(photoId, elapsed, wake);
    } finally {
      await wake.dispose();
    }
  }

  Stream<PhotoAnalysisProgress> _poll(
    String photoId,
    Stopwatch elapsed,
    _PollWake wake,
  ) async* {
    // 검증을 마쳤거나 사진이 종료 상태이면 폴링을 끝낸다.
    while (elapsed.elapsed < waitLimit) {
      wake.reset();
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
        case PhotoUploadStatus.searching:
          // 검증을 통과했다. 특징 추출은 기다리지 않고 탐색 시작으로 마친다.
          yield const PhotoAnalysisProgress(
            status: PhotoAnalysisStatus.searching,
            progress: 1,
            activeStep: 3,
          );
          return;
        case PhotoUploadStatus.validating:
          final server = await _serverProgress(photoId);
          // 검증 중이면 화면 상태를 갱신하고, 폴링 주기나 사진 푸시 중
          // 먼저 오는 쪽에 맞춰 다시 조회한다.
          final stage = _stageFor(elapsed.elapsed, server);
          yield PhotoAnalysisProgress(
            status: PhotoAnalysisStatus.validating,
            progress: _visualProgress[stage],
            activeStep: stage,
          );
          await wake.wait(pollInterval);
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

/// 폴링 사이의 대기. 정해진 주기가 지나거나, 이 사진의 상태 신호가 오면 끝난다.
/// 조회 중에 온 신호도 기억해 두었다가 다음 대기를 바로 끝낸다.
final class _PollWake {
  _PollWake(Stream<String>? signals, String photoId) {
    _subscription = signals?.where((id) => id == photoId).listen((_) {
      _signaled = true;
      final waiter = _waiter;
      if (waiter != null && !waiter.isCompleted) waiter.complete();
    });
  }

  StreamSubscription<String>? _subscription;
  Completer<void>? _waiter;
  var _signaled = false;

  /// 새 조회를 시작할 때 부른다. 이전 신호는 이번 조회에 반영된다.
  void reset() => _signaled = false;

  Future<void> wait(Duration interval) async {
    if (_signaled) return;
    final waiter = Completer<void>();
    _waiter = waiter;
    final timer = Timer(interval, () {
      if (!waiter.isCompleted) waiter.complete();
    });
    try {
      await waiter.future;
    } finally {
      timer.cancel();
      _waiter = null;
    }
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    final waiter = _waiter;
    if (waiter != null && !waiter.isCompleted) waiter.complete();
  }
}
