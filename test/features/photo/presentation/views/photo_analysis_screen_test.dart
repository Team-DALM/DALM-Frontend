import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/features/photo/data/providers/photo_analysis_providers.dart';
import 'package:dalm/features/photo/domain/entities/photo_analysis_progress.dart';
import 'package:dalm/features/photo/domain/repositories/photo_analysis_repository.dart';
import 'package:dalm/features/photo/presentation/views/photo_analysis_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  late Directory tempDirectory;
  late File imageFile;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'dalm_analysis_test_',
    );
    imageFile = File('${tempDirectory.path}${Platform.pathSeparator}photo.png');
    await imageFile.writeAsBytes(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
      ),
    );
  });

  tearDown(() async {
    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  testWidgets('사진 분석 진행 화면을 표시한다', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_buildTestApp(imageFile.path));
    await tester.pump();

    expect(find.text('장면을 읽는 중'), findsOneWidget);
    expect(
      find.byKey(const Key('photoAnalysisLoadingIndicator')),
      findsOneWidget,
    );
    expect(find.textContaining('%'), findsNothing);
    expect(find.text('사진 속 빛과 구도를 읽고 있어요.'), findsOneWidget);
    expect(find.text('잠시만 기다리면 오늘의 탐색이 시작돼요.'), findsOneWidget);
    expect(find.text('장면 이해'), findsOneWidget);
    expect(find.text('빛과 색'), findsOneWidget);
    expect(find.text('구도'), findsOneWidget);
    expect(find.text('안전 확인'), findsOneWidget);
    expect(find.text('앱을 닫아도 등록한 사진의 분석은 계속돼요.'), findsOneWidget);

    final imageSize = tester.getSize(
      find.byKey(const Key('photoAnalysisImage')),
    );
    expect(imageSize.width / imageSize.height, closeTo(4 / 5, 0.001));
    expect(tester.takeException(), isNull);
  });

  testWidgets('좁은 화면에서도 오버플로 없이 표시한다', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 700);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_buildTestApp(imageFile.path));
    await tester.pump();

    expect(find.byKey(const Key('photoAnalysisProgressBadge')), findsOneWidget);
    expect(find.byKey(const Key('photoAnalysisSteps')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final (status, responseIsEarly) in [
    (PhotoAnalysisStatus.searching, true),
    (PhotoAnalysisStatus.searching, false),
    (PhotoAnalysisStatus.rejected, true),
    (PhotoAnalysisStatus.matched, false),
    (PhotoAnalysisStatus.expired, true),
    (PhotoAnalysisStatus.deleted, true),
  ]) {
    testWidgets(
      '분석 진행은 5초 동안 차오르고 $status 응답을 기다린다 (빠른 응답: $responseIsEarly)',
      (tester) async {
        final responses = StreamController<PhotoAnalysisProgress>();
        addTearDown(responses.close);
        final router = GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => PhotoAnalysisScreen(
                imagePath: imageFile.path,
                photoId: 'test-photo-id',
                deleteImageOnDispose: false,
              ),
            ),
            GoRoute(
              path: AppRoutes.home,
              builder: (_, _) => const Text('오늘 화면'),
            ),
            GoRoute(
              path: AppRoutes.photoRecord,
              builder: (_, _) => const Text('기록 화면'),
            ),
            GoRoute(
              path: AppRoutes.photoRejected,
              builder: (_, _) => const Text('재등록 안내 화면'),
            ),
          ],
        );
        addTearDown(router.dispose);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              photoAnalysisRepositoryProvider.overrideWithValue(
                _StreamAnalysisRepository(responses.stream),
              ),
            ],
            child: MaterialApp.router(routerConfig: router),
          ),
        );

        final steps = find.byKey(const Key('photoAnalysisSteps'));
        final fills = find.descendant(
          of: steps,
          matching: find.byType(FractionallySizedBox),
        );
        List<double?> fillWidths() => tester
            .widgetList<FractionallySizedBox>(fills)
            .map((child) => child.widthFactor)
            .toList();

        final response = PhotoAnalysisProgress(
          status: status,
          progress: 1,
          activeStep: 3,
        );
        expect(fillWidths(), [0, 0, 0]);
        if (responseIsEarly) responses.add(response);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(fillWidths(), [closeTo(0.6, 0.01), 0, 0]);
        await tester.pump(const Duration(milliseconds: 3900));
        expect(steps, findsOneWidget);
        expect(fillWidths(), [1, 1, closeTo(0.94, 0.01)]);
        await tester.pump(const Duration(milliseconds: 100));

        if (!responseIsEarly) {
          expect(steps, findsOneWidget);
          expect(fillWidths(), [1, 1, 1]);
          responses.add(response);
          await tester.pump();
        }

        await tester.pumpAndSettle();
        expect(
          find.text(switch (status) {
            PhotoAnalysisStatus.rejected => '재등록 안내 화면',
            PhotoAnalysisStatus.searching => '기록 화면',
            _ => '오늘 화면',
          }),
          findsOneWidget,
        );
      },
    );
  }

  testWidgets('상태 조회 오류가 발생하면 다시 확인 안내를 표시한다', (tester) async {
    await tester.pumpWidget(
      _buildTestApp(
        imageFile.path,
        repository: const _ErrorAnalysisRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('사진 상태를 확인하지 못했어요.'), findsOneWidget);
    expect(find.text('다시 확인하기'), findsOneWidget);
    expect(find.text('0%'), findsNothing);
  });
}

Widget _buildTestApp(
  String imagePath, {
  PhotoAnalysisRepository repository = const _FixedAnalysisRepository(),
}) {
  return ProviderScope(
    overrides: [photoAnalysisRepositoryProvider.overrideWithValue(repository)],
    child: MaterialApp(
      home: PhotoAnalysisScreen(
        imagePath: imagePath,
        photoId: 'test-photo-id',
        deleteImageOnDispose: false,
      ),
    ),
  );
}

final class _ErrorAnalysisRepository implements PhotoAnalysisRepository {
  const _ErrorAnalysisRepository();

  @override
  Future<void> deletePhoto(String photoId) async {}

  @override
  Stream<PhotoAnalysisProgress> watchProgress(String photoId) {
    return Stream.error(StateError('status lookup failed'));
  }
}

final class _FixedAnalysisRepository implements PhotoAnalysisRepository {
  const _FixedAnalysisRepository();

  @override
  Future<void> deletePhoto(String photoId) async {}

  @override
  Stream<PhotoAnalysisProgress> watchProgress(String photoId) {
    return Stream.value(
      const PhotoAnalysisProgress(
        status: PhotoAnalysisStatus.validating,
        progress: 0.64,
        activeStep: 1,
      ),
    );
  }
}

final class _StreamAnalysisRepository implements PhotoAnalysisRepository {
  const _StreamAnalysisRepository(this.progress);

  final Stream<PhotoAnalysisProgress> progress;

  @override
  Future<void> deletePhoto(String photoId) async {}

  @override
  Stream<PhotoAnalysisProgress> watchProgress(String photoId) => progress;
}
