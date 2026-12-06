import 'dart:convert';
import 'dart:io';

import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/features/photo/data/providers/photo_upload_providers.dart';
import 'package:dalm/features/photo/domain/entities/photo_upload_result.dart';
import 'package:dalm/features/photo/domain/entities/photo_upload_status.dart';
import 'package:dalm/features/photo/domain/repositories/photo_upload_repository.dart';
import 'package:dalm/features/photo/presentation/states/photo_upload_failure.dart';
import 'package:dalm/features/photo/presentation/views/photo_upload_failure_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  late Directory tempDirectory;
  late File imageFile;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'dalm_upload_failure_test_',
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

  testWidgets('사진 업로드 실패 화면을 표시한다', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: PhotoUploadFailureScreen(
            imagePath: imageFile.path,
            initialFailure: PhotoUploadFailure.fromError(
              const NetworkException(
                type: NetworkExceptionType.connection,
                message: 'connection failure',
              ),
            ),
            deleteImageOnDispose: false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('업로드하지 못했어요'), findsOneWidget);
    expect(find.text('사진을 남기지 못했어요.'), findsOneWidget);
    expect(find.textContaining('연결이 불안정해'), findsOneWidget);
    expect(find.text('다시 시도하기'), findsOneWidget);
    expect(find.text('나중에'), findsOneWidget);

    final imageSize = tester.getSize(
      find.byKey(const Key('photoUploadFailureImage')),
    );
    expect(imageSize, const Size(280, 350));
    expect(tester.takeException(), isNull);
  });

  const nonRetryableFailures = [
    (413, 'IMAGE_TOO_LARGE', '사진 용량이 너무 커요.', '다른 사진 선택하기'),
    (413, null, '사진 용량이 너무 커요.', '다른 사진 선택하기'),
    (409, 'DUPLICATE_PHOTO', '이미 등록한 사진이에요.', '다른 사진 선택하기'),
    (409, 'TODAY_PHOTO_ALREADY_EXISTS', '오늘은 이미 사진을 등록했어요.', '오늘 화면으로 돌아가기'),
    (409, 'ONBOARDING_REQUIRED', '가입 절차를 마친 뒤', '다시 로그인하기'),
    (415, 'UNSUPPORTED_IMAGE_FORMAT', '지원하지 않는 사진 형식이에요.', '다른 사진 선택하기'),
    (415, 'IMAGE_CONTENT_TYPE_MISMATCH', '사진 형식이 일치하지 않아요.', '다른 사진 선택하기'),
    (422, 'IMAGE_RESOLUTION_TOO_SMALL', '사진 해상도가 너무 낮아요.', '다른 사진 선택하기'),
    (422, 'INVALID_IMAGE_RATIO', '4:5 비율로 다시 맞춘 뒤', '다른 사진 선택하기'),
    (422, 'INVALID_IMAGE', '열 수 없는 사진이에요.', '다른 사진 선택하기'),
    (401, null, '로그인이 필요해요.', '다시 로그인하기'),
  ];

  for (final (status, code, message, action) in nonRetryableFailures) {
    testWidgets('HTTP $status ($code)에는 맞는 안내와 복구 버튼을 표시한다', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ProviderScope(
            child: PhotoUploadFailureScreen(
              imagePath: imageFile.path,
              initialFailure: PhotoUploadFailure.fromError(
                NetworkException(
                  type: NetworkExceptionType.badResponse,
                  message: 'server error',
                  statusCode: status,
                  code: code,
                ),
              ),
              deleteImageOnDispose: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining(message), findsOneWidget);
      expect(find.text(action), findsOneWidget);
      expect(find.text('다시 시도하기'), findsNothing);
    });
  }

  testWidgets('다시 시도한 응답이 용량 초과이면 다른 사진 선택을 안내한다', (tester) async {
    final repository = _RecordingPhotoUploadRepository(
      failure: const NetworkException(
        type: NetworkExceptionType.badResponse,
        message: 'request entity too large',
        statusCode: 413,
      ),
    );

    final router = GoRouter(
      initialLocation: '/upload-failure',
      routes: [
        GoRoute(
          path: '/upload-failure',
          builder: (_, _) => PhotoUploadFailureScreen(
            imagePath: imageFile.path,
            deleteImageOnDispose: false,
          ),
        ),
        GoRoute(
          path: AppRoutes.photoUpload,
          builder: (_, _) => const Scaffold(body: Text('PHOTO_PICKER')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          photoUploadRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    final retry = find.text('다시 시도하기');
    await tester.ensureVisible(retry);
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(repository.uploadedImagePath, imageFile.path);
    expect(find.textContaining('사진 용량이 너무 커요.'), findsOneWidget);
    expect(retry, findsNothing);

    final choosePhoto = find.text('다른 사진 선택하기');
    await tester.ensureVisible(choosePhoto);
    await tester.tap(choosePhoto);
    await tester.pumpAndSettle();
    expect(find.text('PHOTO_PICKER'), findsOneWidget);
  });

  testWidgets('다시 시도하면 같은 파일을 등록하고 분석 화면으로 이동한다', (tester) async {
    final repository = _RecordingPhotoUploadRepository();
    final router = GoRouter(
      initialLocation: '/upload-failure',
      routes: [
        GoRoute(
          path: '/upload-failure',
          builder: (context, state) => PhotoUploadFailureScreen(
            imagePath: imageFile.path,
            deleteImageOnDispose: false,
          ),
        ),
        GoRoute(
          path: AppRoutes.photoAnalysis,
          builder: (context, state) =>
              const Scaffold(body: Text('PHOTO_ANALYSIS')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          photoUploadRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('다시 시도하기'));
    await tester.tap(find.text('다시 시도하기'));
    await tester.pumpAndSettle();

    expect(repository.uploadedImagePath, imageFile.path);
    expect(find.text('PHOTO_ANALYSIS'), findsOneWidget);
  });
}

final class _RecordingPhotoUploadRepository implements PhotoUploadRepository {
  _RecordingPhotoUploadRepository({this.failure});

  final NetworkException? failure;
  String? uploadedImagePath;

  @override
  Future<PhotoUploadResult> uploadPhoto(String imagePath) async {
    uploadedImagePath = imagePath;
    if (failure case final error?) throw error;
    return PhotoUploadResult(
      photoId: 'photo-id',
      status: PhotoUploadStatus.validating,
      registeredAt: DateTime.utc(2026, 8, 15),
    );
  }
}
