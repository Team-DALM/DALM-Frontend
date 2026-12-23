import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/features/photo/data/providers/photo_upload_providers.dart';
import 'package:dalm/features/photo/domain/entities/photo_upload_result.dart';
import 'package:dalm/features/photo/domain/entities/photo_upload_status.dart';
import 'package:dalm/features/photo/domain/repositories/photo_upload_repository.dart';
import 'package:dalm/features/photo/presentation/states/photo_upload_task_state.dart';
import 'package:dalm/features/photo/presentation/view_models/photo_upload_task_view_model.dart';
import 'package:dalm/features/photo/presentation/views/photo_crop_screen.dart';
import 'package:dalm/features/photo/presentation/widgets/crop/photo_crop_viewport.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  late Directory tempDirectory;
  late File imageFile;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp('dalm_crop_test_');
    imageFile = File('${tempDirectory.path}${Platform.pathSeparator}photo.png');
    await imageFile.writeAsBytes(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
      ),
    );
  });

  tearDown(() async {
    await tempDirectory.delete(recursive: true);
  });

  testWidgets('4:5 사진 맞추기 화면을 표시한다', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: PhotoCropScreen(imagePath: imageFile.path)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('사진 맞추기'), findsOneWidget);
    expect(find.text('다음'), findsOneWidget);
    expect(find.text('4 : 5'), findsOneWidget);
    expect(find.text('초기화'), findsOneWidget);
    expect(find.text('회전'), findsOneWidget);
    expect(find.byKey(const Key('photoCropToolbarDivider')), findsOneWidget);

    final viewportSize = tester.getSize(
      find.byKey(const Key('photoCropViewport')),
    );
    final headerSize = tester.getSize(find.byKey(const Key('photoCropHeader')));
    expect(headerSize.height, kToolbarHeight);
    expect(viewportSize.width, 330);
    expect(viewportSize.height, 412.5);
    expect(viewportSize.width / viewportSize.height, closeTo(4 / 5, 0.001));
  });

  testWidgets('다음을 누르면 업로드를 기다리지 않고 바로 올리는 화면으로 이동한다', (tester) async {
    final upload = _PendingUpload();
    final container = ProviderContainer(
      overrides: [photoUploadRepositoryProvider.overrideWithValue(upload)],
    );
    addTearDown(container.dispose);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => PhotoCropScreen(imagePath: imageFile.path),
        ),
        GoRoute(
          path: AppRoutes.photoUploading,
          builder: (_, _) => const Scaffold(body: Text('올리는 화면')),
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
    await tester.pumpAndSettle();

    tester
        .widget<PhotoCropViewport>(find.byType(PhotoCropViewport))
        .onImageReadyChanged(true);
    await tester.pump();
    await tester.runAsync(() async {
      await tester.tap(find.text('다음'));
      for (var frame = 0; frame < 180 && !upload.started.isCompleted; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        await Future<void>.delayed(const Duration(milliseconds: 16));
      }
    });
    await tester.pumpAndSettle();

    // 업로드 응답이 오기 전인데도 이미 올리는 화면이다.
    expect(upload.started.isCompleted, isTrue);
    expect(upload.result.isCompleted, isFalse);
    expect(find.text('올리는 화면'), findsOneWidget);
    final task = container.read(photoUploadTaskProvider);
    expect(task.phase, PhotoUploadTaskPhase.uploading);
    expect(task.imagePath, upload.imagePath);
    expect(upload.imagePath, endsWith('.jpg'));

    upload.result.complete(
      PhotoUploadResult(
        photoId: 'photo-1',
        status: PhotoUploadStatus.validating,
        registeredAt: DateTime.utc(2026, 12, 7),
      ),
    );
    await tester.pump();
    expect(
      container.read(photoUploadTaskProvider).phase,
      PhotoUploadTaskPhase.succeeded,
    );
    await tester.runAsync(() => File(upload.imagePath).delete());
  });

  testWidgets('좁은 화면에서도 사진 좌우 여백을 30으로 유지한다', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: PhotoCropScreen(imagePath: imageFile.path)),
      ),
    );
    await tester.pumpAndSettle();

    final areaFinder = find.byKey(const Key('photoCropArea'));
    final viewportFinder = find.byKey(const Key('photoCropViewport'));
    final areaLeft = tester.getTopLeft(areaFinder).dx;
    final areaRight = tester.getTopRight(areaFinder).dx;
    final viewportLeft = tester.getTopLeft(viewportFinder).dx;
    final viewportRight = tester.getTopRight(viewportFinder).dx;

    expect(viewportLeft - areaLeft, 30);
    expect(areaRight - viewportRight, 30);
  });

  testWidgets('사진을 불러오지 못하면 다음 버튼을 비활성화한다', (tester) async {
    final missingPath =
        '${tempDirectory.path}${Platform.pathSeparator}missing.png';

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: PhotoCropScreen(imagePath: missingPath)),
      ),
    );
    await tester.pumpAndSettle();

    final nextButton = tester.widget<TextButton>(
      find.widgetWithText(TextButton, '다음'),
    );
    expect(nextButton.onPressed, isNull);
  });
}

final class _PendingUpload implements PhotoUploadRepository {
  final started = Completer<void>();
  final result = Completer<PhotoUploadResult>();
  late String imagePath;

  @override
  Future<PhotoUploadResult> uploadPhoto(
    String path, {
    PhotoUploadProgressCallback? onProgress,
  }) {
    imagePath = path;
    started.complete();
    return result.future;
  }
}
