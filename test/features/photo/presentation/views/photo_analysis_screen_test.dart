import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/features/photo/data/providers/photo_analysis_providers.dart';
import 'package:dalm/features/photo/domain/entities/photo_analysis_progress.dart';
import 'package:dalm/features/photo/domain/repositories/photo_analysis_repository.dart';
import 'package:dalm/core/widgets/dalm_button.dart';
import 'package:dalm/features/photo/presentation/views/photo_analysis_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    expect(find.text('사진 올리기'), findsOneWidget);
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

  for (final (status, haptic) in [
    (PhotoAnalysisStatus.searching, 'HapticFeedbackType.lightImpact'),
    (PhotoAnalysisStatus.matched, 'HapticFeedbackType.lightImpact'),
    (PhotoAnalysisStatus.rejected, 'HapticFeedbackType.heavyImpact'),
    (PhotoAnalysisStatus.expired, null),
    (PhotoAnalysisStatus.deleted, null),
  ]) {
    testWidgets('검증 중에는 진행선을 가짜로 채우지 않고, $status 결과가 오면 0.6초 안에 채우고 넘어간다', (
      tester,
    ) async {
      final haptics = _recordHaptics(tester);
      final responses = StreamController<PhotoAnalysisProgress>();
      addTearDown(responses.close);
      await _pumpAnalysisFlow(tester, imageFile.path, responses.stream);

      // 사진 올리기는 끝났고, 검증은 시간을 모르므로 그 뒤 칸을 채우지 않는다.
      await tester.pump();
      expect(_fillWidths(tester), [1, 0, 0, 0]);
      await tester.pump(const Duration(seconds: 8));
      expect(_fillWidths(tester), [1, 0, 0, 0]);
      expect(haptics, isEmpty);

      // 현재 점은 은은하게 깜빡인다.
      final before = _activeStepColor(tester);
      await tester.pump(const Duration(milliseconds: 500));
      expect(_activeStepColor(tester), isNot(before));

      responses.add(_completed(status));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(_fillWidths(tester)[3], lessThan(1));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump();

      expect(find.text(_resultScreenText(status)), findsOneWidget);
      expect(haptics, haptic == null ? isEmpty : [haptic]);
    });
  }

  testWidgets('10초가 넘으면 조금 더 걸린다고 알리고 홈에서 기다리기를 눈에 띄게 한다', (tester) async {
    final responses = StreamController<PhotoAnalysisProgress>();
    addTearDown(responses.close);
    await _pumpAnalysisFlow(tester, imageFile.path, responses.stream);
    await tester.pump();

    expect(find.widgetWithText(TextButton, '홈에서 기다리기'), findsOneWidget);
    expect(find.textContaining('평소보다'), findsNothing);

    await tester.pump(const Duration(seconds: 10));
    expect(find.text('평소보다 조금 더 걸리고 있어요. 홈에서 기다려도 괜찮아요.'), findsOneWidget);
    expect(find.widgetWithText(DalmButton, '홈에서 기다리기'), findsOneWidget);
  });

  testWidgets('동작 줄이기 설정이면 결과가 오자마자 남은 단계를 바로 채운다', (tester) async {
    final responses = StreamController<PhotoAnalysisProgress>();
    addTearDown(responses.close);
    await _pumpAnalysisFlow(
      tester,
      imageFile.path,
      responses.stream,
      disableAnimations: true,
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    responses.add(_completed(PhotoAnalysisStatus.searching));
    await tester.pump();
    await tester.pump();

    expect(find.text('기록 화면'), findsOneWidget);
  });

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

PhotoAnalysisProgress _completed(PhotoAnalysisStatus status) {
  return PhotoAnalysisProgress(status: status, progress: 1, activeStep: 3);
}

String _resultScreenText(PhotoAnalysisStatus status) {
  return switch (status) {
    PhotoAnalysisStatus.rejected => '재등록 안내 화면',
    PhotoAnalysisStatus.searching => '기록 화면',
    _ => '오늘 화면',
  };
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

Color? _activeStepColor(WidgetTester tester) {
  final dot = tester.widget<Container>(
    find.byKey(const Key('photoAnalysisActiveStep')),
  );
  return (dot.decoration! as BoxDecoration).color;
}

List<String> _recordHaptics(WidgetTester tester) {
  final haptics = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        haptics.add(call.arguments as String);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return haptics;
}

Future<void> _pumpAnalysisFlow(
  WidgetTester tester,
  String imagePath,
  Stream<PhotoAnalysisProgress> responses, {
  bool disableAnimations = false,
}) async {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => PhotoAnalysisScreen(
          imagePath: imagePath,
          photoId: 'test-photo-id',
          deleteImageOnDispose: false,
        ),
      ),
      GoRoute(path: AppRoutes.home, builder: (_, _) => const Text('오늘 화면')),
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
          _StreamAnalysisRepository(responses),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(disableAnimations: disableAnimations),
          child: child!,
        ),
      ),
    ),
  );
}
