import 'dart:async';
import 'dart:io';

import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/features/home/data/providers/home_data_providers.dart';
import 'package:dalm/features/home/domain/entities/home_overview.dart';
import 'package:dalm/features/home/domain/repositories/home_repository.dart';
import 'package:dalm/features/photo/data/providers/photo_analysis_providers.dart';
import 'package:dalm/features/photo/data/providers/photo_upload_providers.dart';
import 'package:dalm/features/photo/domain/entities/photo_analysis_progress.dart';
import 'package:dalm/features/photo/domain/repositories/photo_analysis_repository.dart';
import 'package:dalm/features/photo/presentation/routes/photo_upload_failure_route_args.dart';
import 'package:dalm/features/photo/presentation/states/photo_upload_task_state.dart';
import 'package:dalm/features/photo/presentation/view_models/photo_upload_task_view_model.dart';
import 'package:dalm/features/photo/presentation/views/photo_analysis_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../fakes/scripted_photo_upload_repository.dart';

void main() {
  late File imageFile;
  late StreamController<PhotoAnalysisProgress> responses;

  setUp(() async {
    // 업로드 작업이 지울 수 있는 앱 임시 파일 이름을 쓴다.
    imageFile = File(
      '${Directory.systemTemp.path}${Platform.pathSeparator}'
      'dalm_photo_uploading_test_${DateTime.now().microsecondsSinceEpoch}.jpg',
    );
    await imageFile.writeAsBytes(_onePixelPng);
    responses = StreamController<PhotoAnalysisProgress>();
  });

  tearDown(() async {
    // 구독자가 없으면 close()가 끝나지 않으므로 기다리지 않는다.
    unawaited(responses.close());
    if (await imageFile.exists()) await imageFile.delete();
  });

  Future<ProviderContainer> pumpUploading(
    WidgetTester tester,
    ScriptedPhotoUploadRepository upload, {
    List<Duration> retryDelays = const [
      Duration(seconds: 1),
      Duration(seconds: 2),
      Duration(seconds: 4),
    ],
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final container = ProviderContainer(
      overrides: [
        photoUploadRepositoryProvider.overrideWithValue(upload),
        photoUploadRetryDelaysProvider.overrideWithValue(retryDelays),
        photoAnalysisRepositoryProvider.overrideWithValue(
          _StreamAnalysisRepository(responses.stream),
        ),
        homeRepositoryProvider.overrideWithValue(const _IdleHomeRepository()),
      ],
    );
    addTearDown(container.dispose);
    // 자르기 화면이 하듯 업로드를 먼저 시작하고 화면을 연다.
    unawaited(
      container.read(photoUploadTaskProvider.notifier).start(imageFile.path),
    );

    final router = GoRouter(
      initialLocation: AppRoutes.photoUploading,
      routes: [
        GoRoute(
          path: AppRoutes.home,
          builder: (_, _) => const Scaffold(body: Text('오늘 화면')),
          routes: [
            GoRoute(
              path: 'photo/uploading',
              builder: (_, _) => const PhotoAnalysisScreen.uploading(),
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.photoRecord,
          builder: (_, _) => const Text('기록 화면'),
        ),
        GoRoute(
          path: AppRoutes.photoUploadFailure,
          builder: (_, state) {
            final args = state.extra! as PhotoUploadFailureRouteArgs;
            return Text('실패 화면 ${args.imagePath}');
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();
    return container;
  }

  testWidgets('올리는 동안 실제로 보낸 비율을 보여 주고, 다 올리면 이어서 검증을 기다린다', (tester) async {
    final upload = ScriptedPhotoUploadRepository();
    await pumpUploading(tester, upload);

    expect(find.text('사진을 올리고 있어요.'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    // 업로드가 순식간에 끝나 배지를 못 보더라도, 부제목에 글자로 진행률을 알린다.
    expect(find.text('올리는 중 0% · 다 올리면 바로 장면을 읽기 시작해요.'), findsOneWidget);
    expect(find.text('앱을 닫아도 등록한 사진의 분석은 계속돼요.'), findsNothing);
    expect(_fillWidths(tester), [0, 0, 0, 0]);

    upload.progress!(450, 1000);
    await tester.pump();
    expect(find.text('45%'), findsOneWidget);
    expect(find.text('올리는 중 45% · 다 올리면 바로 장면을 읽기 시작해요.'), findsOneWidget);
    expect(_fillWidths(tester).first, closeTo(0.45, 0.001));

    upload.complete();
    await tester.pump();
    await tester.pump();
    expect(find.text('사진 속 빛과 구도를 읽고 있어요.'), findsOneWidget);
    expect(find.textContaining('%'), findsNothing);
    expect(_fillWidths(tester), [1, 0, 0, 0]);

    responses.add(
      const PhotoAnalysisProgress(
        status: PhotoAnalysisStatus.searching,
        progress: 1,
        activeStep: 3,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 650));
    await tester.pump();
    expect(find.text('기록 화면'), findsOneWidget);
  });

  testWidgets('연결 오류면 화면 안에서 다시 보내는 중임을 알린다', (tester) async {
    final upload = ScriptedPhotoUploadRepository(
      failures: [
        const NetworkException(
          type: NetworkExceptionType.connection,
          message: 'offline',
        ),
      ],
    );
    await pumpUploading(tester, upload);
    await tester.pump();

    expect(find.text('연결이 불안정해 다시 보내고 있어요 (1/3)'), findsOneWidget);
    expect(upload.calls, 1);

    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(upload.calls, 2);
    // 다시 보내는 동안에도 몇 번째인지 알리고, 보낸 비율을 보여 준다.
    upload.progress!(300, 1000);
    await tester.pump();
    expect(find.text('연결이 불안정해 다시 보내고 있어요 (1/3)'), findsOneWidget);
    expect(find.text('30%'), findsOneWidget);
  });

  testWidgets('다시 보낼 수 없는 오류면 같은 사진으로 업로드 실패 화면을 연다', (tester) async {
    final upload = ScriptedPhotoUploadRepository();
    final container = await pumpUploading(tester, upload);

    upload.fail(
      const NetworkException(
        type: NetworkExceptionType.badResponse,
        statusCode: 409,
        code: 'DUPLICATE_PHOTO',
        message: '이미 등록된 사진입니다.',
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('실패 화면 ${imageFile.path}'), findsOneWidget);
    expect(
      container.read(photoUploadTaskProvider).phase,
      PhotoUploadTaskPhase.idle,
    );
    expect(imageFile.existsSync(), isTrue);
  });

  for (final (timing, wait) in [
    ('나간 뒤', const Duration(seconds: 1)),
    ('나가는 움직임이 끝나기 전에', const Duration(milliseconds: 150)),
  ]) {
    testWidgets('$timing 이 화면으로 돌아오면 다 올린 뒤에도 사진이 남아 있다', (tester) async {
      final upload = ScriptedPhotoUploadRepository();
      final container = await pumpUploading(tester, upload);
      await tester.tap(find.byKey(const Key('photoAnalysisWaitOnHome')));
      await tester.pump();
      await tester.pump(wait);
      tester.element(find.text('오늘 화면')).go(AppRoutes.photoUploading);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(PhotoAnalysisScreen), findsOneWidget);

      upload.complete();
      await tester.pump();
      // 지운다면 지워질 만큼 기다린다.
      for (var i = 0; i < 20 && imageFile.existsSync(); i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      expect(
        container.read(photoUploadTaskProvider).phase,
        PhotoUploadTaskPhase.succeeded,
      );
      expect(imageFile.existsSync(), isTrue);
    });
  }

  testWidgets('홈에서 기다리기를 누르면 홈으로 가고 업로드는 이어진다', (tester) async {
    final upload = ScriptedPhotoUploadRepository();
    final container = await pumpUploading(tester, upload);

    await tester.tap(find.text('홈에서 기다리기'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('오늘 화면'), findsOneWidget);
    expect(
      container.read(photoUploadTaskProvider).phase,
      PhotoUploadTaskPhase.uploading,
    );
    // 화면이 닫혀도 보내는 중인 파일은 지우지 않는다.
    expect(await tester.runAsync(imageFile.exists), isTrue);

    upload.complete();
    await tester.pump();
    // 다 보낸 뒤 업로드 작업이 실제 파일을 지운다.
    for (var i = 0; i < 20 && imageFile.existsSync(); i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    expect(
      container.read(photoUploadTaskProvider).phase,
      PhotoUploadTaskPhase.succeeded,
    );
    expect(imageFile.existsSync(), isFalse);
  });
}

List<double?> _fillWidths(WidgetTester tester) {
  final fills = find.descendant(
    of: find.byKey(const Key('photoAnalysisSteps')),
    matching: find.byType(FractionallySizedBox),
  );
  return tester
      .widgetList<FractionallySizedBox>(fills)
      .map((child) => child.widthFactor)
      .toList();
}

final class _StreamAnalysisRepository implements PhotoAnalysisRepository {
  const _StreamAnalysisRepository(this.progress);

  final Stream<PhotoAnalysisProgress> progress;

  @override
  Future<void> deletePhoto(String photoId) async {}

  @override
  Stream<PhotoAnalysisProgress> watchProgress(String photoId) => progress;
}

final class _IdleHomeRepository implements HomeRepository {
  const _IdleHomeRepository();

  @override
  Future<HomeOverview> getHomeOverview() => Completer<HomeOverview>().future;
}

const _onePixelPng = <int>[
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x04,
  0x00,
  0x00,
  0x00,
  0xB5,
  0x1C,
  0x0C,
  0x02,
  0x00,
  0x00,
  0x00,
  0x0B,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0xDA,
  0x63,
  0x64,
  0xF8,
  0x0F,
  0x00,
  0x01,
  0x05,
  0x01,
  0x01,
  0x27,
  0x18,
  0xE3,
  0x66,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
];
