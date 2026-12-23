import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/app/theme/dalm_theme.dart';
import 'package:dalm/features/photo/data/providers/photo_camera_providers.dart';
import 'package:dalm/features/photo/data/providers/photo_library_providers.dart';
import 'package:dalm/features/photo/domain/entities/photo_camera_permission_status.dart';
import 'package:dalm/features/photo/domain/repositories/photo_camera_repository.dart';
import 'package:dalm/features/photo/domain/repositories/photo_library_repository.dart';
import 'package:dalm/features/photo/presentation/routes/photo_flow_coordinator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  late _Library library;
  late _Camera camera;

  setUp(() {
    library = _Library();
    camera = _Camera();
  });

  Future<void> open(WidgetTester tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => PhotoFlowCoordinator.choosePhoto(context),
              child: const Text('열기'),
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.photoCrop,
          builder: (_, state) => Scaffold(body: Text('자르기 ${state.extra}')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          photoLibraryRepositoryProvider.overrideWithValue(library),
          photoCameraRepositoryProvider.overrideWithValue(camera),
        ],
        child: MaterialApp.router(theme: DalmTheme.light, routerConfig: router),
      ),
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
    expect(find.text('카메라로 찍기'), findsOneWidget);
  }

  testWidgets('앨범에서 고르면 창을 닫고 바로 자르기로 간다', (tester) async {
    library.path = '/tmp/album.jpg';
    await open(tester);
    await tester.tap(find.text('앨범에서 고르기'));
    await tester.pumpAndSettle();
    expect(find.text('자르기 /tmp/album.jpg'), findsOneWidget);
    expect(find.text('카메라로 찍기'), findsNothing);
  });

  testWidgets('카메라 권한을 다시 허용하면 찍은 사진으로 자르기까지 간다', (tester) async {
    camera
      ..answers = [
        PhotoCameraPermissionStatus.denied,
        PhotoCameraPermissionStatus.granted,
      ]
      ..path = '/tmp/camera.jpg';
    await open(tester);
    await tester.tap(find.text('카메라로 찍기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('카메라 사용 허용'));
    await tester.pumpAndSettle();
    expect(find.text('자르기 /tmp/camera.jpg'), findsOneWidget);
  });

  testWidgets('취소하고 돌아오면 창이 남아 있어 다른 방법을 고를 수 있다', (tester) async {
    camera.answers = [PhotoCameraPermissionStatus.granted];
    await open(tester);
    await tester.tap(find.text('카메라로 찍기'));
    await tester.pumpAndSettle();
    expect(camera.takes, 1);
    expect(find.text('앨범에서 고르기'), findsOneWidget);

    library.path = '/tmp/album.jpg';
    await tester.tap(find.text('앨범에서 고르기'));
    await tester.pumpAndSettle();
    expect(find.text('자르기 /tmp/album.jpg'), findsOneWidget);
  });

  testWidgets('열지 못하면 창 안에 이유를 적고, 다시 누르면 지운다', (tester) async {
    library.error = StateError('no album');
    await open(tester);
    await tester.tap(find.text('앨범에서 고르기'));
    await tester.pumpAndSettle();
    expect(find.textContaining('앨범을 열지 못했어요'), findsOneWidget);

    library.error = null;
    await tester.tap(find.text('앨범에서 고르기'));
    await tester.pumpAndSettle();
    expect(find.textContaining('앨범을 열지 못했어요'), findsNothing);
    expect(find.text('앨범에서 고르기'), findsOneWidget);
  });

  testWidgets('안드로이드가 닫았던 앱의 사진을 되찾으면 한 번만 자르기로 간다', (tester) async {
    library.lost = '/tmp/lost.jpg';
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => PhotoFlowCoordinator.choosePhoto(context),
              child: const Text('열기'),
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.photoCrop,
          builder: (_, state) => Scaffold(body: Text('자르기 ${state.extra}')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [photoLibraryRepositoryProvider.overrideWithValue(library)],
        child: MaterialApp.router(theme: DalmTheme.light, routerConfig: router),
      ),
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
    expect(find.text('자르기 /tmp/lost.jpg'), findsOneWidget);
    expect(router.routerDelegate.currentConfiguration.matches, hasLength(2));
  });
}

final class _Library implements PhotoLibraryRepository {
  String? path;
  String? lost;
  Object? error;

  @override
  Future<String?> selectPhoto() async {
    if (error case final error?) throw error;
    return path;
  }

  @override
  Future<String?> retrieveLostPhoto() async => lost;
}

final class _Camera implements PhotoCameraRepository {
  List<PhotoCameraPermissionStatus> answers = [];
  String? path;
  int takes = 0;

  @override
  Future<PhotoCameraPermissionStatus> checkPermission() async =>
      PhotoCameraPermissionStatus.denied;

  @override
  Future<PhotoCameraPermissionStatus> requestPermission() async =>
      answers.removeAt(0);

  @override
  Future<String?> takePhoto() async {
    takes++;
    return path;
  }

  @override
  Future<bool> openSettings() async => true;
}
