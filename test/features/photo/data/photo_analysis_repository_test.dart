import 'dart:async';

import 'package:dalm/core/error/network_exception.dart';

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
  _FakePhotoAnalysisRemoteDataSource(this._statuses, {this.missing = false});

  final bool missing;

  final List<PhotoUploadStatus> _statuses;
  var requestCount = 0;

  @override
  Future<void> deletePhoto(String photoId) async {}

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
    return PhotoDetailDto(status: status);
  }
}
