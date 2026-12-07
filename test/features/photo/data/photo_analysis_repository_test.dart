import 'dart:async';

import 'package:dalm/features/photo/data/datasources/photo_analysis_remote_data_source.dart';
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
  _FakePhotoAnalysisRemoteDataSource(this._statuses);

  final List<PhotoUploadStatus> _statuses;
  var requestCount = 0;

  @override
  Future<void> deletePhoto(String photoId) async {}

  @override
  Future<PhotoDetailDto> getPhoto(String photoId) async {
    final status = _statuses[requestCount];
    requestCount++;
    return PhotoDetailDto(status: status);
  }
}
