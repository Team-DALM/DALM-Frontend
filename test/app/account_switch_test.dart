import 'dart:async';

import 'package:dalm/app/app.dart';
import 'package:dalm/app/router/app_router.dart';
import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/app/session_end_sync.dart';
import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/core/storage/token_storage_provider.dart';
import 'package:dalm/core/widgets/authenticated_network_image_provider.dart';
import 'package:dalm/features/auth/data/providers/auth_data_providers.dart';
import 'package:dalm/features/home/data/providers/home_data_providers.dart';
import 'package:dalm/features/home/domain/entities/home_overview.dart';
import 'package:dalm/features/home/domain/repositories/home_repository.dart';
import 'package:dalm/features/home/presentation/widgets/home_content.dart';
import 'package:dalm/features/moment/data/datasources/moment_remote_data_source.dart';
import 'package:dalm/features/moment/data/dtos/moment_page_dto.dart';
import 'package:dalm/features/moment/data/dtos/moment_summary_dto.dart';
import 'package:dalm/features/moment/data/dtos/monthly_moment_summary_dto.dart';
import 'package:dalm/features/moment/data/providers/moment_data_providers.dart';
import 'package:dalm/features/moment/presentation/view_models/moment_list_view_model.dart';
import 'package:dalm/features/notification/data/providers/notification_data_providers.dart';
import 'package:dalm/features/notification/domain/entities/app_notification.dart';
import 'package:dalm/features/notification/domain/entities/notification_page.dart';
import 'package:dalm/features/notification/domain/repositories/notification_repository.dart';
import 'package:dalm/features/notification/presentation/providers/fcm_registration_providers.dart';
import 'package:dalm/features/notification/presentation/providers/unread_notification_count_provider.dart';
import 'package:dalm/features/notification/presentation/view_models/notification_list_view_model.dart';
import 'package:dalm/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:dalm/features/profile/data/dtos/profile_dto.dart';
import 'package:dalm/features/profile/data/providers/profile_data_providers.dart';
import 'package:dalm/features/profile/presentation/routes/profile_routes.dart';
import 'package:dalm/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/auth/fakes/auth_fakes.dart';
import 'fakes/app_rig.dart' show settle;

/// 앱을 끄지 않고 A가 나가고 B가 들어왔을 때, A의 것이 하나도 남지 않는지 본다.
/// B의 요청이 실패하거나 응답하지 않을 때가 가장 새기 쉽다.
void main() {
  late MemoryTokenStorage tokens;
  late _Server server;
  late FakeKakaoAuthRepository kakao;
  late ProviderContainer container;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    dotenv.loadFromString(envString: 'API_BASE_URL=https://example.com/v1/');
    tokens = MemoryTokenStorage(accessToken: 'A', refreshToken: 'A');
    server = _Server(tokens);
    kakao = FakeKakaoAuthRepository();
  });

  Future<void> start(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    T perAccount<T>(Ref ref, T value) {
      ref.watch(accountSessionProvider);
      return value;
    }

    container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        appInitialLocationProvider.overrideWithValue(AppRoutes.home),
        tokenStorageProvider.overrideWithValue(tokens),
        authRepositoryProvider.overrideWithValue(FakeAuthRepository(tokens)),
        kakaoAuthRepositoryProvider.overrideWithValue(kakao),
        endFcmSessionProvider.overrideWithValue(() async {}),
        startFcmRegistrationProvider.overrideWithValue(() async {}),
        profileRemoteDataSourceProvider.overrideWith(
          (ref) => perAccount(ref, _Profile(server)),
        ),
        momentRemoteDataSourceProvider.overrideWith(
          (ref) => perAccount(ref, _Moments(server)),
        ),
        homeRepositoryProvider.overrideWith(
          (ref) => perAccount(ref, _Home(server)),
        ),
        notificationRepositoryProvider.overrideWith(
          (ref) => perAccount(ref, _Notifications(server)),
        ),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const DalmApp()),
    );
    await settle(tester);
  }

  Future<void> go(WidgetTester tester, String location) async {
    container.read(appRouterProvider).go(location);
    await settle(tester);
  }

  Future<void> openAccount(WidgetTester tester) async {
    unawaited(
      container
          .read(appRouterProvider)
          .push<void>(ProfileRouteLocations.accountSettings),
    );
    await settle(tester);
  }

  Future<void> openNotifications(WidgetTester tester) async {
    unawaited(
      container.read(appRouterProvider).push<void>(AppRoutes.notifications),
    );
    await settle(tester);
  }

  Future<void> confirm(WidgetTester tester, String tileKey, String text) async {
    await tester.tap(find.byKey(Key(tileKey)));
    await settle(tester);
    await tester.tap(
      find.descendant(of: find.byType(Dialog), matching: find.text(text)),
    );
    await settle(tester);
  }

  /// A가 나 탭까지 본 뒤 로그아웃하고, B가 로그인한다.
  Future<void> switchToB(WidgetTester tester, _Answer answer) async {
    await go(tester, AppRoutes.profile);
    expect(_texts(tester), contains(contains('LABEL-A')));
    await openAccount(tester);
    await confirm(tester, 'logout-tile', '로그아웃');
    expect(container.read(appRouterProvider).state.uri.path, AppRoutes.login);

    server.answer = answer;
    await tokens.saveTokens(accessToken: 'B', refreshToken: 'B');
    container.read(accountSessionProvider.notifier).reset();
    await go(tester, AppRoutes.home);
  }

  for (final answer in _Answer.values) {
    testWidgets('B의 요청이 ${answer.name}일 때 나 탭과 계정에 A가 보이지 않는다', (tester) async {
      await start(tester);
      await switchToB(tester, answer);

      await go(tester, AppRoutes.profile);
      expect(_texts(tester), isNot(contains(contains('-A'))));
      expect(_images(tester), isNot(contains(contains('.com/A/'))));

      await openAccount(tester);
      expect(find.textContaining('NICK-A'), findsNothing);
    });

    testWidgets('B의 요청이 ${answer.name}일 때 홈에 A의 안 읽은 표시가 남지 않는다', (
      tester,
    ) async {
      await start(tester);
      expect(
        tester.widget<HomeContent>(find.byType(HomeContent)).hasUnread,
        isTrue,
      );
      server.onlyNotifications = true;
      await switchToB(tester, answer);

      expect(
        tester.widget<HomeContent>(find.byType(HomeContent)).hasUnread,
        isFalse,
      );
    });
  }

  for (final answer in [_Answer.fail, _Answer.hang]) {
    testWidgets('B의 요청이 ${answer.name}일 때 알림 화면에 A의 것이 하나도 없다', (tester) async {
      await start(tester);
      await openNotifications(tester);
      expect(find.text('A의 알림'), findsOneWidget);
      expect(find.text('모두 읽음'), findsOneWidget);
      container.read(appRouterProvider).pop();
      await settle(tester);
      await switchToB(tester, answer);

      await openNotifications(tester);
      expect(find.text('모두 읽음'), findsNothing);
      expect(find.text('5'), findsNothing);

      await tester.tap(find.text('안 읽음'));
      await settle(tester);
      expect(_texts(tester), isNot(contains(contains('A의'))));
    });
  }

  group('같은 계정에서 새로 받지 못해도', () {
    Future<void> swipeMonths(WidgetTester tester, double dx) async {
      for (var i = 0; i < 5; i++) {
        await tester.drag(
          find.byKey(const Key('profile-month-carousel')),
          Offset(dx, 0),
        );
        await settle(tester, 500);
      }
    }

    bool hasUnread(WidgetTester tester) =>
        tester.widget<HomeContent>(find.byType(HomeContent)).hasUnread;

    testWidgets('보던 카드와 이름을 그대로 둔다', (tester) async {
      await start(tester);
      await go(tester, AppRoutes.profile);
      server.answer = _Answer.fail;
      await go(tester, AppRoutes.home);
      await go(tester, AppRoutes.profile);

      expect(_texts(tester), contains(contains('LABEL-A')));
      expect(_texts(tester), contains(contains('NICK-A')));
      expect(_images(tester), contains(contains('.com/A/current')));
    });

    testWidgets('나 탭에 다시 들어와 달 카드를 넘겼다 돌아오면 사진이 남아 있다', (tester) async {
      await start(tester);
      await go(tester, AppRoutes.profile);
      await go(tester, AppRoutes.home);
      server.answer = _Answer.fail;
      await go(tester, AppRoutes.profile);

      await swipeMonths(tester, -300);
      expect(_images(tester), isNot(contains(contains('.com/A/current'))));
      await swipeMonths(tester, 300);

      expect(_images(tester), contains(contains('.com/A/current')));
    });

    testWidgets('이번 달 카드가 밀려나 있는 채 다시 들어와도 사진이 남아 있다', (tester) async {
      await start(tester);
      await go(tester, AppRoutes.profile);
      await swipeMonths(tester, -300);
      await go(tester, AppRoutes.home);
      server.answer = _Answer.fail;
      await go(tester, AppRoutes.profile);

      await swipeMonths(tester, 300);

      expect(_images(tester), contains(contains('.com/A/current')));
    });

    testWidgets('당겨서 새로고침한 뒤에도 지난 달 카드의 내용이 남아 있다', (tester) async {
      await start(tester);
      await go(tester, AppRoutes.profile);
      await swipeMonths(tester, -300);
      final older = _images(tester);
      expect(older, isNotEmpty);
      await swipeMonths(tester, 300);

      server.answer = _Answer.fail;
      await tester.fling(
        find.byKey(const Key('profile-scroll-view')),
        const Offset(0, 400),
        1000,
      );
      await settle(tester);
      expect(find.text('새로 불러오지 못했어요.'), findsOneWidget);
      await settle(tester, 5000);
      expect(_images(tester), contains(contains('.com/A/current')));

      await swipeMonths(tester, -300);
      expect(_images(tester), older);
      expect(_texts(tester), contains(contains('LABEL-A')));
    });

    testWidgets('홈의 안 읽은 표시를 끄지 않는다', (tester) async {
      await start(tester);
      expect(hasUnread(tester), isTrue);
      await go(tester, AppRoutes.profile);
      server.answer = _Answer.fail;
      await go(tester, AppRoutes.home);

      expect(hasUnread(tester), isTrue);
    });

    testWidgets('연결이 한 번 끊겼을 뿐이면 새 안 읽은 표시를 곧 켠다', (tester) async {
      server.unreadOfA = 0;
      await start(tester);
      expect(hasUnread(tester), isFalse);

      server
        ..unreadOfA = 3
        ..connectionDrops = 1;
      container.invalidate(unreadNotificationCountProvider);
      await settle(tester, 1000);

      expect(hasUnread(tester), isTrue);
    });

    testWidgets('받지 못한 지난 달은 연결이 돌아온 뒤 카드가 다시 보일 때 받는다', (tester) async {
      await start(tester);
      await go(tester, AppRoutes.profile);
      server.answer = _Answer.fail;
      await swipeMonths(tester, -300);
      expect(_images(tester), isEmpty);

      server.answer = _Answer.ok;
      await swipeMonths(tester, 300);
      await swipeMonths(tester, -300);

      expect(_images(tester), isNotEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('알림 탭을 바꾸는 동안 안 읽은 수와 모두 읽음이 깜빡이지 않는다', (tester) async {
      await start(tester);
      await openNotifications(tester);
      server.answer = _Answer.hang;
      await tester.tap(find.text('안 읽음'));
      await settle(tester, 300);

      expect(find.text('모두 읽음'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
    });
  });

  test('새로고침하는 사이 로그인이 끝나면 불러오지 못했다고 알리지 않는다', () async {
    final container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        profileRemoteDataSourceProvider.overrideWithValue(_Profile(server)),
      ],
    );
    container.listen(profileViewModelProvider, (_, _) {});
    await container.read(profileViewModelProvider.future);
    server.answer = _Answer.fail;

    final refreshed = container
        .read(profileViewModelProvider.notifier)
        .refresh();
    container.read(accountSessionProvider.notifier).reset();

    expect(await refreshed, isTrue);
  });

  testWidgets('B의 로그인 방법을 모르면 탈퇴해도 A의 카카오 연결을 끊지 않는다', (tester) async {
    await start(tester);
    await switchToB(tester, _Answer.fail);
    await go(tester, AppRoutes.profile);
    await openAccount(tester);

    await confirm(tester, 'delete-account-tile', '회원 탈퇴');

    expect(kakao.unlinkCount, 0);
  });

  testWidgets('A가 고른 달로 B의 순간들을 열지 않는다', (tester) async {
    await start(tester);
    container.read(momentMonthProvider.notifier).select('2026-05');
    container.read(accountSessionProvider.notifier).reset();

    expect(container.read(momentMonthProvider), isNull);
  });

  test('목록을 닫은 사이 푸시가 온 뒤 계정이 바뀌어도 A의 알림을 보여 주지 않는다', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        notificationRepositoryProvider.overrideWith((ref) {
          ref.watch(accountSessionProvider);
          return _Notifications(server);
        }),
      ],
    );
    final screen = container.listen(
      notificationListViewModelProvider,
      (_, _) {},
    );
    await container.read(notificationListViewModelProvider.future);
    screen.close();

    container.invalidate(notificationListViewModelProvider);
    container.read(dropSessionDataProvider)();
    server.answer = _Answer.fail;
    container.listen(notificationListViewModelProvider, (_, _) {});
    expect(
      container.read(notificationListViewModelProvider).asData,
      isNull,
      reason: '받는 동안에도 A의 목록이 잠깐 보이면 안 된다.',
    );
    await pumpEventQueue();

    expect(
      container.read(notificationListViewModelProvider),
      isA<AsyncError<Object?>>(),
    );
  });
}

List<String> _texts(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(find.bySubtype<Text>()))
    text.data ?? '',
];

List<String> _images(WidgetTester tester) => [
  for (final image in tester.widgetList<Image>(find.byType(Image)))
    if (image.image case final AuthenticatedNetworkImageProvider provider)
      provider.imageUrl,
];

enum _Answer { ok, fail, hang }

/// 저장된 토큰의 주인('A' 또는 'B')에 맞춰 답하는 서버.
class _Server {
  _Server(this._tokens);

  final MemoryTokenStorage _tokens;
  _Answer answer = _Answer.ok;

  int unreadOfA = 5;

  /// 남은 수만큼 알림 요청이 연결 오류로 끝난다.
  int connectionDrops = 0;

  /// true면 [answer]를 알림 요청에만 적용한다.
  bool onlyNotifications = false;

  Future<T> reply<T>(
    T Function(String owner) make, {
    bool notifications = false,
  }) async {
    final owner = _tokens.accessToken;
    if (owner == null) throw _error(401);
    if (notifications && connectionDrops > 0) {
      connectionDrops--;
      throw const NetworkException(
        type: NetworkExceptionType.connection,
        message: 'x',
      );
    }
    switch (onlyNotifications && !notifications ? _Answer.ok : answer) {
      case _Answer.ok:
        return make(owner);
      case _Answer.fail:
        throw _error(404);
      case _Answer.hang:
        return Completer<T>().future;
    }
  }

  static NetworkException _error(int status) => NetworkException(
    type: NetworkExceptionType.badResponse,
    message: 'x',
    statusCode: status,
  );
}

class _Profile implements ProfileRemoteDataSource {
  _Profile(this._server);

  final _Server _server;

  @override
  Future<ProfileDto> getMyProfile() => _server.reply(
    (owner) => ProfileDto(
      id: owner,
      nickname: 'NICK-$owner',
      createdAt: DateTime.utc(2026, 3, 3),
      photoCount: 7,
      matchCount: 1,
      receivedPostcardCount: 0,
    ),
  );

  @override
  Future<String> getMyLoginProvider() =>
      _server.reply((owner) => owner == 'A' ? 'KAKAO' : 'APPLE');

  @override
  Future<void> withdrawMyAccount() async {}
}

class _Moments implements MomentRemoteDataSource {
  _Moments(this._server);

  final _Server _server;

  @override
  Future<MomentPageDto> getMoments({
    required String status,
    String? cursor,
    int size = 20,
    String? month,
  }) => _server.reply(
    (owner) => MomentPageDto(
      items: [
        MomentSummaryDto(
          photoId: 'photo-$owner',
          imageUrl: 'https://example.com/$owner/$month.jpg',
          status: 'EXPIRED',
          registeredAt: DateTime.utc(2026, 12, 3),
        ),
      ],
      hasNext: false,
    ),
  );

  @override
  Future<MonthlyMomentSummaryDto> getMonthlySummary({String? month}) =>
      _server.reply(
        (owner) => MonthlyMomentSummaryDto(
          month: month ?? '2026-12',
          photoCount: 9,
          analyzedPhotoCount: 9,
          registrationHours: const {10: 9},
          featureCounts: {
            'scene': {'tag$owner': 8},
          },
          featureLabels: {
            'scene': {'tag$owner': 'LABEL-$owner'},
          },
        ),
      );
}

class _Home implements HomeRepository {
  _Home(this._server);

  final _Server _server;

  @override
  Future<HomeOverview> getHomeOverview() => _server.reply(
    (_) => const HomeOverview(
      canRegister: true,
      todayPhoto: null,
      searchingMoments: [],
      recentMatch: null,
      unviewedMatchCount: 0,
    ),
  );
}

class _Notifications implements NotificationRepository {
  _Notifications(this._server);

  final _Server _server;

  @override
  Future<NotificationPage> getNotifications({
    bool unreadOnly = false,
    int size = 20,
    String? cursor,
  }) => _server.reply(
    notifications: true,
    (owner) => NotificationPage(
      items: [
        AppNotification(
          id: 'notification-$owner',
          type: 'MATCHED',
          title: '$owner의 알림',
          message: '',
          targetType: null,
          targetId: null,
          isRead: false,
          createdAt: DateTime.utc(2026, 12, 23),
        ),
      ],
      unreadCount: owner == 'A' ? _server.unreadOfA : 0,
      nextCursor: null,
      hasNext: false,
    ),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
