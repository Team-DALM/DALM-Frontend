import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/features/photo/data/providers/photo_upload_providers.dart';
import 'package:dalm/features/photo/domain/entities/photo_upload_result.dart';
import 'package:dalm/features/photo/domain/entities/photo_upload_status.dart';
import 'package:dalm/features/photo/domain/repositories/photo_upload_repository.dart';
import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/features/photo/presentation/routes/photo_upload_failure_route_args.dart';
import 'package:dalm/features/photo/presentation/states/photo_upload_failure.dart';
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

  for (final succeeds in [true, false]) {
    final destination = succeeds ? '분석 화면' : '등록 실패 화면';
    testWidgets('사진 등록 중 움직이는 진행바를 표시하고 $destination으로 이동한다', (tester) async {
      final upload = _PendingUpload();
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => PhotoCropScreen(imagePath: imageFile.path),
          ),
          GoRoute(
            path: AppRoutes.photoAnalysis,
            builder: (_, _) => const Scaffold(body: Text('분석 화면')),
          ),
          GoRoute(
            path: AppRoutes.photoUploadFailure,
            builder: (_, state) {
              final args = state.extra! as PhotoUploadFailureRouteArgs;
              expect(args.imagePath, upload.imagePath);
              expect(args.failure.recovery, PhotoUploadRecovery.choosePhoto);
              expect(args.failure.message, contains('이미 등록한 사진'));
              return const Scaffold(body: Text('등록 실패 화면'));
            },
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [photoUploadRepositoryProvider.overrideWithValue(upload)],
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
        for (
          var frame = 0;
          frame < 180 && !upload.started.isCompleted;
          frame++
        ) {
          await tester.pump(const Duration(milliseconds: 16));
          await Future<void>.delayed(const Duration(milliseconds: 16));
        }
        expect(find.text('사진을 등록하고 있어요.'), findsOneWidget);
        expect(upload.started.isCompleted, isTrue);
      });

      final bar = find.byType(LinearProgressIndicator);
      expect(find.text('사진을 등록하고 있어요.'), findsOneWidget);
      expect(tester.widget<LinearProgressIndicator>(bar).value, isNull);
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.binding.hasScheduledFrame, isTrue);
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, '다음'))
            .onPressed,
        isNull,
      );

      if (succeeds) {
        upload.result.complete(
          PhotoUploadResult(
            photoId: 'photo-1',
            status: PhotoUploadStatus.validating,
            registeredAt: DateTime.utc(2026, 12, 7),
          ),
        );
      } else {
        upload.result.completeError(
          const NetworkException(
            type: NetworkExceptionType.badResponse,
            statusCode: 409,
            code: 'DUPLICATE_PHOTO',
            message: '이미 등록된 사진입니다.',
          ),
        );
      }
      await tester.pumpAndSettle();
      expect(bar, findsNothing);
      expect(find.text(destination), findsOneWidget);
      await tester.runAsync(() => File(upload.imagePath).delete());
    });
  }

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
  Future<PhotoUploadResult> uploadPhoto(String path) {
    imagePath = path;
    started.complete();
    return result.future;
  }
}
