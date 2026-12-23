import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dalm/app/app.dart';
import 'package:dalm/app/phone_portrait_lock.dart';
import 'package:dalm/core/network/dio_provider.dart';
import 'package:dalm/core/storage/token_storage_provider.dart';
import 'package:dalm/features/auth/presentation/views/login_screen.dart';
import 'package:dalm/features/home/data/providers/home_data_providers.dart';
import 'package:dalm/features/home/domain/entities/home_overview.dart';
import 'package:dalm/features/home/domain/repositories/home_repository.dart';
import 'package:dalm/features/home/presentation/pages/home_page.dart';
import 'package:dalm/features/notification/presentation/providers/fcm_registration_providers.dart';
import 'package:dalm/features/notification/presentation/providers/unread_notification_count_provider.dart';
import 'package:dalm/features/onboarding/presentation/views/splash_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/auth/fakes/auth_fakes.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    dotenv.loadFromString(envString: 'API_BASE_URL=https://example.com/v1/');
  });

  testWidgets('시작 화면에서 홈을 미리 부르고, 홈으로 넘어가도 다시 부르지 않는다', (tester) async {
    final home = _HomeRepository();
    var unreadRequests = 0;
    final container = _container(
      home,
      tokenStorage: MemoryTokenStorage(refreshToken: 'refresh'),
      onUnread: () => unreadRequests++,
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const DalmApp()),
    );

    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(home.requests, 1);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
    expect(home.requests, 1);
    expect(unreadRequests, 1);
    // 앱 전체에 세로 고정이 걸려 있다.
    expect(find.byType(PhonePortraitLock), findsOneWidget);
  });

  testWidgets('로그인하지 않은 사람의 홈은 미리 부르지 않는다', (tester) async {
    final home = _HomeRepository();
    final container = _container(home, tokenStorage: MemoryTokenStorage());
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const DalmApp()),
    );

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsNothing);
    expect(home.requests, 0);
  });

  testWidgets('시작할 때 로그인이 끝나 있으면 안내 없이 로그인 화면으로 간다', (tester) async {
    final home = _HomeRepository();
    final container = _container(
      home,
      tokenStorage: MemoryTokenStorage(refreshToken: 'refresh'),
      refreshStatus: 401,
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const DalmApp()),
    );

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('로그인이 만료됐어요. 다시 로그인해 주세요.'), findsNothing);
    expect(home.requests, 0);
  });
}

ProviderContainer _container(
  _HomeRepository home, {
  required MemoryTokenStorage tokenStorage,
  int refreshStatus = 200,
  void Function()? onUnread,
}) {
  final container = ProviderContainer.test(
    overrides: [
      tokenStorageProvider.overrideWithValue(tokenStorage),
      homeRepositoryProvider.overrideWithValue(home),
      unreadNotificationCountProvider.overrideWithBuild((_, _) async {
        onUnread?.call();
        return 0;
      }),
      checkInitialNotificationProvider.overrideWithValue(() async {}),
      startFcmRegistrationProvider.overrideWithValue(
        () => Completer<void>().future,
      ),
    ],
  );
  container.read(refreshDioProvider).httpClientAdapter = _RefreshAdapter(
    refreshStatus,
  );
  return container;
}

final class _HomeRepository implements HomeRepository {
  int requests = 0;

  @override
  Future<HomeOverview> getHomeOverview() async {
    requests++;
    return const HomeOverview(
      canRegister: true,
      todayPhoto: null,
      searchingMoments: [],
      recentMatch: null,
      unviewedMatchCount: 0,
    );
  }
}

final class _RefreshAdapter implements HttpClientAdapter {
  _RefreshAdapter(this.status);

  final int status;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    jsonEncode({
      if (status == 200)
        'data': {'access_token': 'access', 'refresh_token': 'refresh'},
      if (status != 200)
        'error': {'code': 'REFRESH_TOKEN_EXPIRED', 'message': '만료'},
    }),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}
