import 'dart:async';

import 'package:dalm/core/error/network_exception.dart';

import 'package:dalm/features/photo/data/datasources/photo_analysis_remote_data_source.dart';
import 'package:dalm/features/photo/data/dtos/photo_analysis_progress_dto.dart';
import 'package:dalm/features/photo/data/dtos/photo_detail_dto.dart';
import 'package:dalm/features/photo/data/repositories/photo_analysis_repository_impl.dart';
import 'package:dalm/features/photo/domain/entities/photo_analysis_progress.dart';
import 'package:dalm/features/photo/domain/entities/photo_upload_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('VALIDATING 상태를 다시 조회한 뒤 SEARCHING에서 종료한다', () async {
    final dataSource = _FakePhotoAnalysisRemoteDataSource([
      PhotoUploadStatus.validating,
      PhotoUploadStatus.validating,
      PhotoUploadStatus.searching,
    ]);
    final repository = PhotoAnalysisRepositoryImpl(
      dataSource,
      pollInterval: Duration.zero,
      stageDuration: Duration.zero,
    );

    final states = await repository.watchProgress('photo-id').toList();

    expect(dataSource.requestCount, 3);
    expect(states.last.status, PhotoAnalysisStatus.searching);
    expect(states.last.progress, 1);
  });

  test('검증 중에는 앞 두 칸을 채우고, 검증을 통과하면 특징 추출을 기다리지 않고 마친다', () async {
    final source = _FakePhotoAnalysisRemoteDataSource(
      [
        PhotoUploadStatus.validating,
        PhotoUploadStatus.searching,
        PhotoUploadStatus.searching,
      ],
      progress: const [
        PhotoAnalysisProgressDto(
          validationStatus: 'PROCESSING',
          progressPercent: 0,
        ),
        PhotoAnalysisProgressDto(
          validationStatus: 'PASSED',
          embeddingStatus: 'PROCESSING',
          progressPercent: 50,
        ),
      ],
    );
    final states = await PhotoAnalysisRepositoryImpl(
      source,
      pollInterval: Duration.zero,
      // 시간으로는 마지막 칸까지 넘어가도, 서버 단계의 칸을 넘지 않는다.
      stageDuration: Duration.zero,
    ).watchProgress('photo-id').toList();

    expect(states.map((s) => s.status), [
      PhotoAnalysisStatus.validating,
      PhotoAnalysisStatus.searching,
    ]);
    expect(states.map((s) => s.activeStep), [1, 3]);
    // 탐색 상태가 되면 특징 추출 단계를 조회하지 않고 바로 마친다.
    expect(source.requestCount, 2);
    expect(source.progressRequestCount, 1);
  });

  test('사진 푸시가 오면 폴링 주기를 기다리지 않고 바로 다시 조회한다', () async {
    final signals = StreamController<String>.broadcast();
    addTearDown(signals.close);
    final source = _FakePhotoAnalysisRemoteDataSource([
      PhotoUploadStatus.validating,
      PhotoUploadStatus.searching,
    ]);
    final repository = PhotoAnalysisRepositoryImpl(
      source,
      pollInterval: const Duration(minutes: 1),
      stageDuration: Duration.zero,
      statusSignals: signals.stream,
    );

    final states = <PhotoAnalysisProgress>[];
    final done = repository.watchProgress('photo-id').forEach(states.add);
    await pumpEventQueue();
    expect(states.single.status, PhotoAnalysisStatus.validating);

    // 다른 사진의 푸시는 무시한다.
    signals.add('other-photo-id');
    await pumpEventQueue();
    expect(source.requestCount, 1);

    signals.add('photo-id');
    await done.timeout(const Duration(seconds: 1));

    expect(source.requestCount, 2);
    expect(states.last.status, PhotoAnalysisStatus.searching);
  });

  test('조회 중에 온 사진 푸시도 놓치지 않고 바로 다시 조회한다', () async {
    final signals = StreamController<String>.broadcast(sync: true);
    addTearDown(signals.close);
    final source = _FakePhotoAnalysisRemoteDataSource(
      [PhotoUploadStatus.validating, PhotoUploadStatus.searching],
      onGetPhoto: (count) {
        if (count == 1) signals.add('photo-id');
      },
    );

    final states = await PhotoAnalysisRepositoryImpl(
      source,
      pollInterval: const Duration(minutes: 1),
      stageDuration: Duration.zero,
      statusSignals: signals.stream,
    ).watchProgress('photo-id').toList().timeout(const Duration(seconds: 1));

    expect(states.last.status, PhotoAnalysisStatus.searching);
    expect(source.requestCount, 2);
  });

  test('서버 단계 기록이 없으면 예전처럼 사진 상태만 보고 마친다', () async {
    final source = _FakePhotoAnalysisRemoteDataSource(
      [PhotoUploadStatus.validating, PhotoUploadStatus.searching],
      progress: const [PhotoAnalysisProgressDto()],
    );
    final states = await PhotoAnalysisRepositoryImpl(
      source,
      pollInterval: Duration.zero,
      stageDuration: Duration.zero,
    ).watchProgress('photo-id').toList();

    expect(states.first.activeStep, 3);
    expect(states.last.status, PhotoAnalysisStatus.searching);
    expect(source.requestCount, 2);
  });

  test('진행률 응답을 읽는다', () {
    final dto = PhotoAnalysisProgressDto.fromJson({
      'validation_status': 'PASSED',
      'embedding_status': 'PROCESSING',
      'progress_percent': 50,
    });
    expect(dto.validationPassed, isTrue);
    expect(dto.embeddingFinished, isFalse);
    expect(dto.progressPercent, 50);
    expect(PhotoAnalysisProgressDto.fromJson({}).isUnknown, isTrue);
  });

  test('분석이 오래 걸리면 대기를 종료하고 이후 재조회할 수 있다', () async {
    final dataSource = _FakePhotoAnalysisRemoteDataSource([
      PhotoUploadStatus.validating,
    ]);
    final repository = PhotoAnalysisRepositoryImpl(
      dataSource,
      pollInterval: const Duration(milliseconds: 35),
      waitLimit: const Duration(milliseconds: 25),
    );
    await expectLater(
      repository.watchProgress('photo-id').toList(),
      throwsA(isA<TimeoutException>()),
    );
    expect(dataSource.requestCount, 1);
  });

  for (final (wire, expected) in [
    ('MATCHED', PhotoAnalysisStatus.matched),
    ('EXPIRED', PhotoAnalysisStatus.expired),
    ('DELETED', PhotoAnalysisStatus.deleted),
  ]) {
    test('VALIDATING 다음에 $wire를 받아도 정상 종료한다', () async {
      final source = _FakePhotoAnalysisRemoteDataSource([
        PhotoUploadStatus.validating,
        PhotoUploadStatus.fromWireValue(wire),
      ]);
      final result = await PhotoAnalysisRepositoryImpl(
        source,
        pollInterval: Duration.zero,
      ).watchProgress('photo-id').toList();
      expect(result.map((item) => item.status), [
        PhotoAnalysisStatus.validating,
        expected,
      ]);
      expect(result.last.isComplete, isTrue);
      expect(source.requestCount, 2);
    });
  }

  test('사진 조회의 PHOTO_NOT_FOUND는 삭제 종료로 처리한다', () async {
    final source = _FakePhotoAnalysisRemoteDataSource([], missing: true);
    final result = await PhotoAnalysisRepositoryImpl(source)
        .watchProgress('photo-id')
        .single;
    expect(result.status, PhotoAnalysisStatus.deleted);
    expect(result.isComplete, isTrue);
  });

  test('REJECTED 상태를 받으면 추가 조회 없이 종료한다', () async {
    final dataSource = _FakePhotoAnalysisRemoteDataSource([
      PhotoUploadStatus.rejected,
    ]);
    final repository = PhotoAnalysisRepositoryImpl(
      dataSource,
      pollInterval: Duration.zero,
    );

    final states = await repository.watchProgress('photo-id').toList();

    expect(dataSource.requestCount, 1);
    expect(states.single.status, PhotoAnalysisStatus.rejected);
  });

  test('알 수 없는 상태는 오류로 처리한다', () async {
    final repository = PhotoAnalysisRepositoryImpl(
      _FakePhotoAnalysisRemoteDataSource([PhotoUploadStatus.unknown]),
      pollInterval: Duration.zero,
    );

    expect(
      repository.watchProgress('photo-id').toList(),
      throwsA(isA<FormatException>()),
    );
  });
}

final class _FakePhotoAnalysisRemoteDataSource
    implements PhotoAnalysisRemoteDataSource {
  _FakePhotoAnalysisRemoteDataSource(
    this._statuses, {
    this.missing = false,
    this.progress,
    this.onGetPhoto,
  });

  final bool missing;

  /// 사진 조회가 몇 번째인지(1부터) 알려 준다.
  final void Function(int count)? onGetPhoto;

  /// 조회마다 돌려줄 서버 단계. null이면 옛 서버처럼 조회가 실패한다.
  final List<PhotoAnalysisProgressDto>? progress;
  var progressRequestCount = 0;

  final List<PhotoUploadStatus> _statuses;
  var requestCount = 0;

  @override
  Future<void> deletePhoto(String photoId) async {}

  @override
  Future<PhotoAnalysisProgressDto> getAnalysisProgress(String photoId) async {
    final items = progress;
    if (items == null) {
      throw const NetworkException(
        type: NetworkExceptionType.badResponse,
        message: 'not found',
        statusCode: 404,
      );
    }
    final item = items[progressRequestCount.clamp(0, items.length - 1)];
    progressRequestCount++;
    return item;
  }

  @override
  Future<PhotoDetailDto> getPhoto(String photoId) async {
    if (missing) {
      throw const NetworkException(
        type: NetworkExceptionType.badResponse,
        message: '사진을 찾을 수 없습니다.',
        statusCode: 404,
        code: 'PHOTO_NOT_FOUND',
      );
    }
    final status = _statuses[requestCount];
    requestCount++;
    onGetPhoto?.call(requestCount);
    return PhotoDetailDto(status: status);
  }
}
