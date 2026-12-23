import 'package:dalm/features/onboarding/data/onboarding_intro_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/core/network/auth/session_end.dart';
import 'package:dalm/core/network/auth/token_refresher.dart';
import 'package:dalm/core/network/dio_provider.dart';
import 'package:dalm/core/storage/token_storage.dart';
import 'package:dalm/core/storage/token_storage_provider.dart';
import 'package:dalm/features/home/domain/entities/home_overview.dart';
import 'package:dalm/features/home/presentation/view_models/home_view_model.dart';
import 'package:dalm/features/notification/presentation/providers/fcm_registration_providers.dart';
import 'package:dalm/features/notification/presentation/providers/unread_notification_count_provider.dart';
import 'package:dalm/features/onboarding/presentation/views/splash_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('Refresh Token이 없으면 온보딩 화면으로 이동한다', (tester) async {
    final tokenStorage = _MemoryTokenStorage();

    await _pumpSplash(tester, tokenStorage: tokenStorage);

    expect(find.text('ONBOARDING'), findsOneWidget);
  });

  testWidgets('온보딩을 완료하고 로그아웃한 상태에서는 로그인으로 이동한다', (tester) async {
    await OnboardingIntroPreferences.markComplete();
    await _pumpSplash(tester, tokenStorage: _MemoryTokenStorage());
    expect(find.text('LOGIN'), findsOneWidget);
  });

  testWidgets('토큰 재발급에 성공하면 홈으로 이동한다', (tester) async {
    final tokenStorage = _MemoryTokenStorage(refreshToken: 'old-refresh-token');
    final dio = _createRefreshDio((options) {
      expect(options.uri.path, '/v1/auth/refresh');
      expect(options.data, {'refresh_token': 'old-refresh-token'});

      return _jsonResponse(200, {
        'data': {
          'access_token': 'new-access-token',
          'refresh_token': 'new-refresh-token',
        },
        'error': null,
      });
    });

    await _pumpSplash(tester, tokenStorage: tokenStorage, refreshDio: dio);

    expect(find.text('HOME'), findsOneWidget);
    expect(tokenStorage.accessToken, 'new-access-token');
    expect(tokenStorage.refreshToken, 'new-refresh-token');

    dio.close(force: true);
  });

  testWidgets('Refresh Token이 거부되면 토큰을 삭제하고 로그인으로 이동한다', (tester) async {
    final tokenStorage = _MemoryTokenStorage(
      accessToken: 'old-access-token',
      refreshToken: 'expired-refresh-token',
    );
    final dio = _createRefreshDio((options) {
      return _jsonResponse(401, {
        'data': null,
        'error': {
          'code': 'REFRESH_TOKEN_EXPIRED',
          'message': 'Refresh Token이 만료되었습니다.',
        },
      });
    });

    await _pumpSplash(tester, tokenStorage: tokenStorage, refreshDio: dio);

    expect(find.text('LOGIN'), findsOneWidget);
    expect(tokenStorage.accessToken, isNull);
    expect(tokenStorage.refreshToken, isNull);
    expect(tokenStorage.clearCount, 1);

    dio.close(force: true);
  });

  testWidgets('Refresh Token 요청이 잘못되면 토큰을 삭제하고 로그인으로 이동한다', (tester) async {
    final tokenStorage = _MemoryTokenStorage(
      accessToken: 'old-access-token',
      refreshToken: 'invalid-refresh-token',
    );
    final dio = _createRefreshDio((options) {
      return _jsonResponse(422, {
        'data': null,
        'error': {
          'code': 'VALIDATION_ERROR',
          'message': 'Refresh Token이 올바르지 않습니다.',
        },
      });
    });

    await _pumpSplash(tester, tokenStorage: tokenStorage, refreshDio: dio);

    expect(find.text('LOGIN'), findsOneWidget);
    expect(tokenStorage.accessToken, isNull);
    expect(tokenStorage.refreshToken, isNull);
    expect(tokenStorage.clearCount, 1);

    dio.close(force: true);
  });

  for (final (name, fail) in <(String, _RequestHandler)>[
    (
      '연결 없음',
      (options) => throw DioException.connectionError(
        requestOptions: options,
        reason: '연결 없음',
      ),
    ),
    (
      '시간 초과',
      (options) => throw DioException.receiveTimeout(
        timeout: const Duration(seconds: 15),
        requestOptions: options,
      ),
    ),
    ('서버 오류', (_) => _jsonResponse(503, {})),
    ('엉뚱한 응답', (_) => _jsonResponse(200, {'data': 'not a token'})),
  ]) {
    testWidgets('$name 때문에 확인하지 못하면 로그인을 유지하고, 다시 시도하면 홈으로 간다', (tester) async {
      final tokenStorage = _MemoryTokenStorage(
        accessToken: 'old-access-token',
        refreshToken: 'old-refresh-token',
      );
      var online = false;
      var requests = 0;
      final dio = _createRefreshDio((options) {
        requests++;
        return online ? _refreshedResponse() : fail(options);
      });
      addTearDown(() => dio.close(force: true));

      await _pumpSplash(tester, tokenStorage: tokenStorage, refreshDio: dio);

      expect(find.text('LOGIN'), findsNothing);
      expect(find.text(_checkFailed), findsOneWidget);
      // 글자를 키우면 안내와 겹치므로 로고 아래 문구는 비켜 준다.
      expect(find.textContaining('서로 다른 하루가'), findsNothing);
      expect(tokenStorage.refreshToken, 'old-refresh-token');
      expect(tokenStorage.clearCount, 0);

      // 스스로 계속 다시 시도하지는 않는다.
      await tester.pump(const Duration(minutes: 1));
      expect(requests, 1);

      // 다시 시도해도 안 되면 그대로 머문다.
      await tester.tap(find.text('다시 시도'));
      await tester.pumpAndSettle();
      expect(requests, 2);
      expect(find.text(_checkFailed), findsOneWidget);

      online = true;
      await tester.tap(find.text('다시 시도'));
      await tester.pumpAndSettle();
      expect(find.text('HOME'), findsOneWidget);
      expect(tokenStorage.refreshToken, 'new-refresh-token');
    });
  }

  testWidgets('연결을 고치고 앱으로 돌아오면 누르지 않아도 한 번 더 확인한다', (tester) async {
    final tokenStorage = _MemoryTokenStorage(refreshToken: 'old-refresh-token');
    var online = false;
    final dio = _createRefreshDio(
      (_) => online ? _refreshedResponse() : _jsonResponse(503, {}),
    );
    addTearDown(() => dio.close(force: true));
    await _pumpSplash(tester, tokenStorage: tokenStorage, refreshDio: dio);
    expect(find.text(_checkFailed), findsOneWidget);

    online = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('기기 저장소를 못 읽으면 다시 시도하게 하고, 또 못 읽으면 로그인으로 보낸다', (tester) async {
    await OnboardingIntroPreferences.markComplete();
    final tokenStorage = _MemoryTokenStorage(refreshToken: 'old-refresh-token')
      ..readError = Exception('저장소 잠김');

    await _pumpSplash(tester, tokenStorage: tokenStorage);
    expect(find.text(_checkFailed), findsOneWidget);

    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(find.text('LOGIN'), findsOneWidget);
    // 잠깐 못 읽은 것일 수 있으므로 저장된 로그인은 지우지 않는다.
    expect(tokenStorage.clearCount, 0);
    expect(tokenStorage.refreshToken, 'old-refresh-token');
  });

  testWidgets('이용이 제한돼 로그인으로 가면 그 이유를 남긴다', (tester) async {
    final tokenStorage = _MemoryTokenStorage(refreshToken: 'old-refresh-token');
    final dio = _createRefreshDio(
      (_) => _jsonResponse(403, {
        'data': null,
        'error': {'code': 'ACCOUNT_RESTRICTED', 'message': '이용이 제한된 계정입니다.'},
      }),
    );
    addTearDown(() => dio.close(force: true));

    final container = await _pumpSplash(
      tester,
      tokenStorage: tokenStorage,
      refreshDio: dio,
    );

    expect(find.text('LOGIN'), findsOneWidget);
    expect(tokenStorage.refreshToken, isNull);
    expect(container.read(sessionEndProvider), SessionEndReason.restricted);
  });

  testWidgets('푸시 등록이 끝나지 않아도 홈으로 넘어간다', (tester) async {
    final tokenStorage = _MemoryTokenStorage(refreshToken: 'old-refresh-token');
    final dio = _createRefreshDio((_) => _refreshedResponse());
    addTearDown(() => dio.close(force: true));
    var started = false;

    await _pumpSplash(
      tester,
      tokenStorage: tokenStorage,
      refreshDio: dio,
      startPush: () {
        started = true;
        return Completer<void>().future;
      },
    );

    expect(started, isTrue);
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('앱을 연 알림을 확인하지 못해도 정해진 시간 안에 홈으로 넘어간다', (tester) async {
    final tokenStorage = _MemoryTokenStorage(refreshToken: 'old-refresh-token');
    final dio = _createRefreshDio((_) => _refreshedResponse());
    addTearDown(() => dio.close(force: true));

    await _pumpSplash(
      tester,
      tokenStorage: tokenStorage,
      refreshDio: dio,
      checkInitialNotification: (_) => Completer<void>().future,
    );

    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('알림을 눌러 앱을 열었으면 관련 탭 위에 그 화면을 연다', (tester) async {
    final tokenStorage = _MemoryTokenStorage(refreshToken: 'old-refresh-token');
    final dio = _createRefreshDio((_) => _refreshedResponse());
    addTearDown(() => dio.close(force: true));

    await _pumpSplash(
      tester,
      tokenStorage: tokenStorage,
      refreshDio: dio,
      startPush: () => Completer<void>().future,
      checkInitialNotification: (ref) async {
        ref
            .read(pendingNotificationLocationProvider.notifier)
            .set('/matches/m-1');
      },
    );
    expect(find.text('MATCH m-1'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('MOMENTS'), findsOneWidget);
  });
}

const _checkFailed = '로그인 상태를 확인하지 못했어요.\n연결을 확인하고 다시 시도해 주세요.';

ResponseBody _refreshedResponse() => _jsonResponse(200, {
  'data': {
    'access_token': 'new-access-token',
    'refresh_token': 'new-refresh-token',
  },
  'error': null,
});

Future<ProviderContainer> _pumpSplash(
  WidgetTester tester, {
  required _MemoryTokenStorage tokenStorage,
  Dio? refreshDio,
  Future<void> Function()? startPush,
  Future<void> Function(Ref ref)? checkInitialNotification,
}) async {
  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const Scaffold(body: Text('ONBOARDING')),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const Scaffold(body: Text('LOGIN')),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const Scaffold(body: Text('HOME')),
      ),
      GoRoute(
        path: AppRoutes.moments,
        builder: (context, state) => const Scaffold(body: Text('MOMENTS')),
      ),
      GoRoute(
        path: '/matches/:id',
        builder: (context, state) =>
            Scaffold(body: Text('MATCH ${state.pathParameters['id']}')),
      ),
    ],
  );

  final overrides = [
    tokenStorageProvider.overrideWithValue(tokenStorage),
    homeViewModelProvider.overrideWithBuild((_, _) async => _emptyHome),
    unreadNotificationCountProvider.overrideWithBuild((_, _) async => 0),
    startFcmRegistrationProvider.overrideWithValue(startPush ?? () async {}),
    checkInitialNotificationProvider.overrideWith(
      (ref) =>
          () async => checkInitialNotification?.call(ref),
    ),
  ];

  if (refreshDio != null) {
    overrides.add(
      tokenRefresherProvider.overrideWithValue(
        TokenRefresher(dio: refreshDio, tokenStorage: tokenStorage),
      ),
    );
  }

  final container = ProviderContainer.test(overrides: overrides);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();

  addTearDown(router.dispose);
  return container;
}

const _emptyHome = HomeOverview(
  canRegister: true,
  todayPhoto: null,
  searchingMoments: [],
  recentMatch: null,
  unviewedMatchCount: 0,
);

Dio _createRefreshDio(_RequestHandler handler) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.com/v1/'));
  dio.httpClientAdapter = _FakeHttpClientAdapter(handler);
  return dio;
}

typedef _RequestHandler = FutureOr<ResponseBody> Function(
  RequestOptions options,
);

final class _FakeHttpClientAdapter implements HttpClientAdapter {
  _FakeHttpClientAdapter(this._handler);

  final _RequestHandler _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return _handler(options);
  }

  @override
  void close({bool force = false}) {}
}

final class _MemoryTokenStorage implements TokenStorage {
  _MemoryTokenStorage({this.accessToken, this.refreshToken});

  String? accessToken;
  String? refreshToken;
  int clearCount = 0;

  /// 있으면 저장소를 읽을 때 던진다.
  Object? readError;

  @override
  Future<String?> readAccessToken() async => accessToken;

  @override
  Future<String?> readRefreshToken() async {
    if (readError case final error?) throw error;
    return refreshToken;
  }

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
  }

  @override
  Future<void> clearTokens() async {
    clearCount++;
    accessToken = null;
    refreshToken = null;
  }
}

ResponseBody _jsonResponse(int statusCode, Map<String, dynamic> body) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}
