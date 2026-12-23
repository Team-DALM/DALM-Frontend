import 'dart:async';

import 'package:dalm/app/theme/dalm_theme.dart';
import 'package:dalm/features/photo/data/providers/photo_camera_providers.dart';
import 'package:dalm/features/photo/data/providers/photo_library_providers.dart';
import 'package:dalm/features/photo/domain/entities/photo_camera_permission_status.dart';
import 'package:dalm/features/photo/domain/repositories/photo_camera_repository.dart';
import 'package:dalm/features/photo/domain/repositories/photo_library_repository.dart';
import 'package:dalm/features/photo/presentation/views/photo_upload_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('사진 등록 화면에 필요한 콘텐츠를 표시한다', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: DalmTheme.light,
          home: PhotoUploadScreen(onPicked: (_) {}),
        ),
      ),
    );

    expect(find.text('오늘의 사진'), findsOneWidget);
    expect(find.text('오늘은 어떤 장면을\n남기고 싶나요?'), findsOneWidget);
    expect(find.text('세로 4:5로 잘라서 올려요.'), findsOneWidget);
    expect(find.text('카메라로 찍기'), findsOneWidget);
    expect(find.text('앨범에서 고르기'), findsOneWidget);
    expect(find.text('사진은 공개 피드에 올라가지 않아요.'), findsOneWidget);
  });

  testWidgets('앨범 선택 시 권한 안내 없이 시스템 사진 선택기를 연다', (tester) async {
    final repository = _FakePhotoLibraryRepository(
      photoPath: '/tmp/selected-photo.jpg',
    );
    String? selectedPath;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          photoLibraryRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(
          theme: DalmTheme.light,
          home: PhotoUploadScreen(onPicked: (path) => selectedPath = path),
        ),
      ),
    );

    await tester.ensureVisible(find.text('앨범에서 고르기'));
    await tester.tap(find.text('앨범에서 고르기'));
    await tester.pumpAndSettle();

    expect(find.text('사진 접근 권한이 필요해요'), findsNothing);
    expect(repository.selectPhotoCount, 1);
    expect(selectedPath, '/tmp/selected-photo.jpg');
  });

  testWidgets('Android에서 중단된 사진 선택 결과를 복구해 전달한다', (tester) async {
    final repository = _FakePhotoLibraryRepository(
      recoveredPhotoPath: '/tmp/recovered-photo.jpg',
    );
    String? recoveredPath;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          photoLibraryRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(
          theme: DalmTheme.light,
          home: PhotoUploadScreen(onPicked: (path) => recoveredPath = path),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(recoveredPath, '/tmp/recovered-photo.jpg');
  });

  testWidgets('사진 선택기가 열려 있는 동안 중복 실행을 막는다', (tester) async {
    final repository = _PendingPhotoLibraryRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          photoLibraryRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(
          theme: DalmTheme.light,
          home: PhotoUploadScreen(onPicked: (_) {}),
        ),
      ),
    );

    await tester.ensureVisible(find.text('앨범에서 고르기'));
    await tester.tap(find.text('앨범에서 고르기'));
    await tester.pump();
    await tester.tap(find.text('앨범에서 고르기'));
    await tester.pump();

    expect(repository.selectPhotoCount, 1);
    repository.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('시스템 카메라 권한을 거절하면 권한 안내를 표시한다', (tester) async {
    final repository = _FakePhotoCameraRepository(
      permissionStatus: PhotoCameraPermissionStatus.denied,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          photoCameraRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(
          theme: DalmTheme.light,
          home: PhotoUploadScreen(onPicked: (_) {}),
        ),
      ),
    );

    await tester.ensureVisible(find.text('카메라로 찍기'));
    await tester.tap(find.text('카메라로 찍기'));
    await tester.pumpAndSettle();

    expect(find.text('카메라 사용 권한이 필요해요'), findsOneWidget);
    expect(find.text('카메라 사용 허용'), findsOneWidget);
    expect(find.text('지금은 허용하지 않기'), findsOneWidget);
    expect(repository.permissionRequestCount, 1);
  });

  testWidgets('카메라 권한 허용 후 촬영 결과를 전달한다', (tester) async {
    final repository = _FakePhotoCameraRepository(
      permissionStatus: PhotoCameraPermissionStatus.granted,
      photoPath: '/tmp/today-photo.jpg',
    );
    String? capturedPhotoPath;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          photoCameraRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(
          theme: DalmTheme.light,
          home: PhotoUploadScreen(onPicked: (path) => capturedPhotoPath = path),
        ),
      ),
    );

    await tester.ensureVisible(find.text('카메라로 찍기'));
    await tester.tap(find.text('카메라로 찍기'));
    await tester.pumpAndSettle();

    expect(repository.permissionRequestCount, 1);
    expect(repository.takePhotoCount, 1);
    expect(capturedPhotoPath, '/tmp/today-photo.jpg');
    expect(find.text('카메라 사용 권한이 필요해요'), findsNothing);
  });

  testWidgets('카메라 권한이 이미 있으면 안내 없이 바로 촬영한다', (tester) async {
    final repository = _FakePhotoCameraRepository(
      currentPermissionStatus: PhotoCameraPermissionStatus.granted,
      permissionStatus: PhotoCameraPermissionStatus.granted,
      photoPath: '/tmp/today-photo.jpg',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          photoCameraRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(
          theme: DalmTheme.light,
          home: PhotoUploadScreen(onPicked: (_) {}),
        ),
      ),
    );

    await tester.ensureVisible(find.text('카메라로 찍기'));
    await tester.tap(find.text('카메라로 찍기'));
    await tester.pumpAndSettle();

    expect(find.text('카메라 사용 권한이 필요해요'), findsNothing);
    expect(repository.permissionRequestCount, 0);
    expect(repository.takePhotoCount, 1);
  });

  testWidgets('카메라 권한이 영구 거부되면 설정 이동을 안내한다', (tester) async {
    final repository = _FakePhotoCameraRepository(
      permissionStatus: PhotoCameraPermissionStatus.permanentlyDenied,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          photoCameraRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(
          theme: DalmTheme.light,
          home: PhotoUploadScreen(onPicked: (_) {}),
        ),
      ),
    );

    await tester.ensureVisible(find.text('카메라로 찍기'));
    await tester.tap(find.text('카메라로 찍기'));
    await tester.pumpAndSettle();

    expect(find.text('설정에서 카메라를 허용해 주세요'), findsOneWidget);
    expect(repository.permissionRequestCount, 1);
    expect(repository.takePhotoCount, 0);

    final openSettingsButton = find.widgetWithText(FilledButton, '설정 열기');
    final cancelButton = find.widgetWithText(FilledButton, '취소');
    expect(tester.getSize(openSettingsButton), tester.getSize(cancelButton));
    expect(
      tester.getTopLeft(openSettingsButton).dy,
      lessThan(tester.getTopLeft(cancelButton).dy),
    );

    await tester.tap(find.text('설정 열기'));
    await tester.pumpAndSettle();

    expect(repository.openSettingsCount, 1);
  });

  testWidgets('앨범을 열지 못하면 그 자리에 이유를 적는다', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          photoLibraryRepositoryProvider.overrideWithValue(
            _FakePhotoLibraryRepository(fails: true),
          ),
        ],
        child: MaterialApp(
          theme: DalmTheme.light,
          home: PhotoUploadScreen(onPicked: (_) {}),
        ),
      ),
    );

    await tester.ensureVisible(find.text('앨범에서 고르기'));
    await tester.tap(find.text('앨범에서 고르기'));
    await tester.pumpAndSettle();

    expect(find.textContaining('앨범을 열지 못했어요'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  for (final (name, size, scale) in [
    ('휴대폰', const Size(402, 874), 1.0),
    ('작은 휴대폰', const Size(320, 568), 1.0),
    ('작은 휴대폰의 큰 글씨', const Size(320, 568), 2.0),
  ]) {
    testWidgets('$name에서 글이 넘치지 않고 안내까지 볼 수 있다', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 62, bottom: 34);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: DalmTheme.light,
            home: PhotoUploadScreen(onPicked: (_) {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final note = find.text('사진은 공개 피드에 올라가지 않아요.');
      if (scale == 1 && size.height > 800) {
        expect(tester.getRect(note).bottom, lessThanOrEqualTo(874 - 34));
      }
      await tester.ensureVisible(note);
      await tester.pumpAndSettle();
      expect(tester.getRect(note).bottom, lessThanOrEqualTo(size.height - 34));
    });
  }

  testWidgets('글씨가 커서 화면이 넘쳐도 오류를 보이는 곳까지 올린다', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(375, 667)
      // 안드로이드의 아래쪽 이동 막대
      ..padding = const FakeViewPadding(bottom: 48);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          photoLibraryRepositoryProvider.overrideWithValue(
            _FakePhotoLibraryRepository(fails: true),
          ),
        ],
        child: MaterialApp(
          theme: DalmTheme.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: PhotoUploadScreen(onPicked: (_) {}),
        ),
      ),
    );
    await tester.ensureVisible(find.text('앨범에서 고르기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('앨범에서 고르기'));
    await tester.pumpAndSettle();
    final error = tester.getRect(find.textContaining('앨범을 열지 못했어요'));
    expect(error.bottom, lessThanOrEqualTo(667 - 48));
  });
}

final class _FakePhotoCameraRepository implements PhotoCameraRepository {
  _FakePhotoCameraRepository({
    required this.permissionStatus,
    this.currentPermissionStatus = PhotoCameraPermissionStatus.denied,
    this.photoPath,
  });

  final PhotoCameraPermissionStatus permissionStatus;
  final PhotoCameraPermissionStatus currentPermissionStatus;
  final String? photoPath;

  int permissionRequestCount = 0;
  int takePhotoCount = 0;
  int openSettingsCount = 0;

  @override
  Future<PhotoCameraPermissionStatus> checkPermission() async {
    return currentPermissionStatus;
  }

  @override
  Future<PhotoCameraPermissionStatus> requestPermission() async {
    permissionRequestCount += 1;
    return permissionStatus;
  }

  @override
  Future<String?> takePhoto() async {
    takePhotoCount += 1;
    return photoPath;
  }

  @override
  Future<bool> openSettings() async {
    openSettingsCount += 1;
    return true;
  }
}

final class _FakePhotoLibraryRepository implements PhotoLibraryRepository {
  _FakePhotoLibraryRepository({
    this.photoPath,
    this.recoveredPhotoPath,
    this.fails = false,
  });

  final String? photoPath;
  final String? recoveredPhotoPath;
  final bool fails;

  int selectPhotoCount = 0;

  @override
  Future<String?> selectPhoto() async {
    selectPhotoCount += 1;
    if (fails) throw StateError('no album');
    return photoPath;
  }

  @override
  Future<String?> retrieveLostPhoto() async => recoveredPhotoPath;
}

final class _PendingPhotoLibraryRepository implements PhotoLibraryRepository {
  final _selection = Completer<String?>();
  int selectPhotoCount = 0;

  void complete() => _selection.complete();

  @override
  Future<String?> selectPhoto() {
    selectPhotoCount += 1;
    return _selection.future;
  }

  @override
  Future<String?> retrieveLostPhoto() async => null;
}
