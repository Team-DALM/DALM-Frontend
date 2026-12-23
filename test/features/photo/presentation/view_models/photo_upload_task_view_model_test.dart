import 'dart:async';
import 'dart:io';

import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/features/home/data/providers/home_data_providers.dart';
import 'package:dalm/features/home/domain/entities/home_overview.dart';
import 'package:dalm/features/home/domain/repositories/home_repository.dart';
import 'package:dalm/features/photo/data/providers/photo_upload_providers.dart';
import 'package:dalm/features/photo/presentation/states/photo_upload_failure.dart';
import 'package:dalm/features/photo/presentation/states/photo_upload_task_state.dart';
import 'package:dalm/features/photo/presentation/view_models/photo_upload_task_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/scripted_photo_upload_repository.dart';

void main() {
  ProviderContainer createContainer(ScriptedPhotoUploadRepository upload) {
    final container = ProviderContainer(
      overrides: [
        photoUploadRepositoryProvider.overrideWithValue(upload),
        photoUploadRetryDelaysProvider.overrideWithValue(const [
          Duration.zero,
          Duration.zero,
          Duration.zero,
        ]),
        homeRepositoryProvider.overrideWithValue(const _UnusedHomeRepository()),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('보낸 비율을 1% 단위로 알리고, 다 보내면 결과를 남긴다', () async {
    final upload = ScriptedPhotoUploadRepository();
    final container = createContainer(upload);
    final states = <PhotoUploadTaskState>[];
    container.listen(
      photoUploadTaskProvider,
      (_, next) => states.add(next),
      fireImmediately: false,
    );

    final done = container
        .read(photoUploadTaskProvider.notifier)
        .start('/tmp/a.jpg');
    await pumpEventQueue();
    upload.progress!(100, 1000);
    upload.progress!(104, 1000); // 같은 10%라 다시 알리지 않는다.
    upload.progress!(620, 1000);
    upload.complete();
    await done;

    expect(states.map((state) => (state.phase, state.sentPercent)).toList(), [
      (PhotoUploadTaskPhase.uploading, 0),
      (PhotoUploadTaskPhase.uploading, 10),
      (PhotoUploadTaskPhase.uploading, 62),
      (PhotoUploadTaskPhase.succeeded, 100),
    ]);
    expect(states.last.result?.photoId, 'photo-1');
  });

  for (final type in [
    NetworkExceptionType.connection,
    NetworkExceptionType.connectionTimeout,
    NetworkExceptionType.sendTimeout,
  ]) {
    test('연결 오류($type)는 최대 3번 다시 보내고 그 안에 성공하면 성공이다', () async {
      final upload = ScriptedPhotoUploadRepository(
        failures: [_network(type), _network(type), _network(type)],
      );
      final container = createContainer(upload);
      final attempts = <int>[];
      container.listen(photoUploadTaskProvider, (_, next) {
        if (next.phase == PhotoUploadTaskPhase.retrying) {
          attempts.add(next.retryAttempt);
        }
      });

      final done = container
          .read(photoUploadTaskProvider.notifier)
          .start('/tmp/a.jpg');
      for (var i = 0; i < 20 && upload.calls < 4; i++) {
        await Future<void>.delayed(Duration.zero);
      }
      await pumpEventQueue();
      upload.complete();
      await done;

      expect(upload.calls, 4);
      expect(attempts, [1, 2, 3]);
      expect(
        container.read(photoUploadTaskProvider).phase,
        PhotoUploadTaskPhase.succeeded,
      );
    });
  }

  test('3번 다시 보내도 연결 오류면 실패로 끝낸다', () async {
    final upload = ScriptedPhotoUploadRepository(
      failures: List.filled(4, _network(NetworkExceptionType.connection)),
    );
    final container = createContainer(upload);

    await container.read(photoUploadTaskProvider.notifier).start('/tmp/a.jpg');

    final state = container.read(photoUploadTaskProvider);
    expect(upload.calls, 4);
    expect(state.phase, PhotoUploadTaskPhase.failed);
    expect(state.failure?.recovery, PhotoUploadRecovery.retry);
    expect(state.imagePath, '/tmp/a.jpg');
  });

  for (final error in [
    const NetworkException(
      type: NetworkExceptionType.badResponse,
      statusCode: 409,
      code: 'DUPLICATE_PHOTO',
      message: '이미 등록된 사진입니다.',
    ),
    _network(NetworkExceptionType.receiveTimeout),
  ]) {
    test('다시 보낼 수 없는 오류(${error.type.name})는 바로 실패로 끝낸다', () async {
      final upload = ScriptedPhotoUploadRepository(failures: [error]);
      final container = createContainer(upload);

      await container
          .read(photoUploadTaskProvider.notifier)
          .start('/tmp/a.jpg');

      expect(upload.calls, 1);
      expect(
        container.read(photoUploadTaskProvider).phase,
        PhotoUploadTaskPhase.failed,
      );
    });
  }

  test('보내는 중 화면이 닫히면 파일을 맡았다가 다 보낸 뒤 지운다', () async {
    final file = File(
      '${Directory.systemTemp.path}${Platform.pathSeparator}'
      'dalm_photo_task_test_${DateTime.now().microsecondsSinceEpoch}.jpg',
    );
    await file.writeAsBytes([1, 2, 3]);
    addTearDown(() async {
      if (await file.exists()) await file.delete();
    });
    final upload = ScriptedPhotoUploadRepository();
    final container = createContainer(upload);
    final task = container.read(photoUploadTaskProvider.notifier);

    final done = task.start(file.path);
    await pumpEventQueue();
    expect(task.keepImageAfterScreenCloses(), isTrue);
    expect(await file.exists(), isTrue);

    upload.complete();
    await done;
    expect(await file.exists(), isFalse);
  });

  test('홈에서 올리는 화면으로 돌아오면 다 보낸 뒤에도 사진을 지우지 않는다', () async {
    final file = File(
      '${Directory.systemTemp.path}${Platform.pathSeparator}'
      'dalm_photo_back_test_${DateTime.now().microsecondsSinceEpoch}.jpg',
    );
    await file.writeAsBytes([1, 2, 3]);
    addTearDown(() async {
      if (await file.exists()) await file.delete();
    });
    final upload = ScriptedPhotoUploadRepository();
    final container = createContainer(upload);
    final task = container.read(photoUploadTaskProvider.notifier);

    final done = task.start(file.path);
    await pumpEventQueue();
    task
      ..screenOpened()
      ..keepImageAfterScreenCloses()
      ..screenOpened();
    upload.complete();
    await done;

    expect(await file.exists(), isTrue);
  });

  test('실패한 사진은 홈에서 다시 시도할 수 있게 남긴다', () async {
    final upload = ScriptedPhotoUploadRepository(
      failures: [
        const NetworkException(
          type: NetworkExceptionType.badResponse,
          statusCode: 500,
          message: 'server',
        ),
      ],
    );
    final container = createContainer(upload);
    final task = container.read(photoUploadTaskProvider.notifier);

    await task.start('/tmp/a.jpg');

    expect(task.keepImageAfterScreenCloses(), isTrue);
    task.clear();
    expect(
      container.read(photoUploadTaskProvider).phase,
      PhotoUploadTaskPhase.idle,
    );
    expect(task.keepImageAfterScreenCloses(), isFalse);
  });
}

NetworkException _network(NetworkExceptionType type) =>
    NetworkException(type: type, message: type.name);

final class _UnusedHomeRepository implements HomeRepository {
  const _UnusedHomeRepository();

  @override
  Future<HomeOverview> getHomeOverview() => Completer<HomeOverview>().future;
}
