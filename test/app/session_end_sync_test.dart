import 'dart:convert';
import 'dart:typed_data';

import 'package:dalm/app/app.dart';
import 'package:dalm/app/router/app_router.dart';
import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/core/network/auth/session_end.dart';
import 'package:dalm/core/network/dio_provider.dart';
import 'package:dalm/core/storage/token_storage_provider.dart';
import 'package:dalm/features/auth/presentation/views/login_screen.dart';
import 'package:dalm/features/home/data/providers/home_data_providers.dart';
import 'package:dalm/features/home/domain/entities/home_overview.dart';
import 'package:dalm/features/home/domain/repositories/home_repository.dart';
import 'package:dalm/features/home/presentation/pages/home_page.dart';
import 'package:dalm/features/notification/presentation/providers/unread_notification_count_provider.dart';
import 'package:dalm/features/photo/presentation/view_models/photo_upload_task_view_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/fakes/auth_fakes.dart';

const _expiredMessage = '로그인이 만료됐어요. 다시 로그인해 주세요.';
const _restrictedMessage = '현재 이용이 제한된 계정이에요.';

void main() {
  late MemoryTokenStorage tokenStorage;
  late ProviderContainer container;
  late List<String> locations;

  setUp(() {
    dotenv.loadFromString(envString: 'API_BASE_URL=https://example.com/v1/');
    tokenStorage = MemoryTokenStorage(
      accessToken: 'access',
      refreshToken: 'refresh',
    );
  });

  Future<void> pumpApp(WidgetTester tester, {required String location}) async {
    container = ProviderContainer.test(
      overrides: [
        appInitialLocationProvider.overrideWithValue(location),
        tokenStorageProvider.overrideWithValue(tokenStorage),
        homeRepositoryProvider.overrideWithValue(_EmptyHomeRepository()),
        unreadNotificationCountProvider.overrideWithBuild((_, _) async => 3),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const DalmApp()),
    );
    await tester.pumpAndSettle();

    final GoRouter router = container.read(appRouterProvider);
    locations = [];
    void record() => locations.add(router.state.uri.path);
    router.routerDelegate.addListener(record);
    addTearDown(() => router.routerDelegate.removeListener(record));
  }

  /// 여러 화면이 한꺼번에 보낸 요청. 실패는 각 화면이 다루므로 여기서는 삼킨다.
  Future<void> requestTogether(WidgetTester tester) async {
    final dio = container.read(dioProvider);
    await tester.runAsync(
      () => Future.wait([
        for (final path in ['photos/today', 'moments', 'users/me'])
          dio.get<void>(path).then<void>((_) {}, onError: (Object _) {}),
      ]),
    );
    await tester.pumpAndSettle();
  }

  void answer({required int status, required String code}) {
    container.read(dioProvider).httpClientAdapter = _Adapter(status, code);
  }

  void answerRefresh({required int status, required String code}) {
    container.read(refreshDioProvider).httpClientAdapter = _Adapter(
      status,
      code,
    );
  }

  testWidgets('쓰는 중에 로그인이 만료되면 로그인 화면으로 한 번 가서 이유를 알려 준다', (tester) async {
    await pumpApp(tester, location: AppRoutes.home);
    answer(status: 401, code: 'ACCESS_TOKEN_EXPIRED');
    answerRefresh(status: 401, code: 'REFRESH_TOKEN_EXPIRED');

    await requestTogether(tester);

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);
    expect(find.text(_expiredMessage), findsOneWidget);
    expect(locations, [AppRoutes.login]);
    expect(tokenStorage.refreshToken, isNull);
    // 안내는 한 번으로 끝나고, 다음 로그인 때 다시 나오지 않는다.
    expect(container.read(sessionEndProvider), isNull);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text(_expiredMessage), findsNothing);
  });

  testWidgets('이용이 제한되면 만료가 아니라 제한됐다고 알려 준다', (tester) async {
    await pumpApp(tester, location: AppRoutes.home);
    answer(status: 403, code: 'ACCOUNT_RESTRICTED');

    await requestTogether(tester);

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text(_restrictedMessage), findsOneWidget);
    expect(find.text(_expiredMessage), findsNothing);
    expect(locations, [AppRoutes.login]);
  });

  testWidgets('로그인이 끝나면 이전 사용자의 데이터를 비운다', (tester) async {
    await pumpApp(tester, location: AppRoutes.home);
    final session = container.read(accountSessionProvider);
    final oldDio = container.read(dioProvider);
    final upload = container.read(photoUploadTaskProvider.notifier);
    var uploadChanges = 0;
    container.listen(photoUploadTaskProvider, (_, _) => uploadChanges++);
    upload.state = upload.state.copyWith(sentFraction: .5);
    expect(uploadChanges, 1);

    container
        .read(sessionEndProvider.notifier)
        .report(SessionEndReason.expired);
    await tester.pumpAndSettle();

    expect(container.read(accountSessionProvider), session + 1);
    expect(container.read(dioProvider), isNot(same(oldDio)));
    expect(container.read(photoUploadTaskProvider).sentFraction, 0);
  });

  testWidgets('서버 오류로 재발급하지 못한 것은 로그인을 끝내지 않는다', (tester) async {
    await pumpApp(tester, location: AppRoutes.home);
    answer(status: 401, code: 'ACCESS_TOKEN_EXPIRED');
    answerRefresh(status: 503, code: 'UNAVAILABLE');

    await requestTogether(tester);

    expect(find.byType(HomePage), findsOneWidget);
    expect(locations, isEmpty);
    expect(tokenStorage.refreshToken, 'refresh');
  });

  testWidgets('로그인 화면에서는 끝난 로그인을 다시 알리지 않는다', (tester) async {
    await pumpApp(tester, location: AppRoutes.login);

    container
        .read(sessionEndProvider.notifier)
        .report(SessionEndReason.expired);
    await tester.pumpAndSettle();

    expect(find.text(_expiredMessage), findsNothing);
    expect(locations, isEmpty);
    expect(container.read(sessionEndProvider), isNull);
  });
}

final class _EmptyHomeRepository implements HomeRepository {
  @override
  Future<HomeOverview> getHomeOverview() async => const HomeOverview(
    canRegister: true,
    todayPhoto: null,
    searchingMoments: [],
    recentMatch: null,
    unviewedMatchCount: 0,
  );
}

final class _Adapter implements HttpClientAdapter {
  _Adapter(this.status, this.code);

  final int status;
  final String code;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    jsonEncode({
      'data': null,
      'error': {'code': code, 'message': code},
    }),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}
