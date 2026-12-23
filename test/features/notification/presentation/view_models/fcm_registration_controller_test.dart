import 'dart:async';

import 'package:dalm/app/language_change_sync.dart';
import 'package:dalm/core/storage/token_storage.dart';
import 'package:dalm/core/storage/token_storage_provider.dart';
import 'package:dalm/features/notification/data/providers/notification_data_providers.dart';
import 'package:dalm/features/notification/data/services/fcm_messaging_service.dart';
import 'package:dalm/features/notification/data/services/notification_permission_service.dart';
import 'package:dalm/features/notification/domain/entities/device_platform.dart';
import 'package:dalm/features/notification/domain/repositories/device_token_repository.dart';
import 'package:dalm/features/notification/domain/repositories/notification_repository.dart';
import 'package:dalm/features/notification/presentation/providers/fcm_registration_providers.dart';
import 'package:dalm/features/notification/presentation/view_models/fcm_registration_controller.dart';

import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('로그인 상태에서 권한 허용 후 현재 토큰과 갱신 토큰을 등록한다', () async {
    final messaging = _FakeFcmMessagingService();
    final repository = _FakeDeviceTokenRepository();
    final controller = FcmRegistrationController(
      permissionService: _FakeNotificationPermissionService(),
      messagingService: messaging,
      deviceTokenRepository: repository,
      notificationRepository: _FakeNotificationRepository(),
      tokenStorage: _FakeTokenStorage(accessToken: 'access-token'),
      onForegroundMessage: (_) {},
      onNotificationOpened: (_, _) {},
    );
    addTearDown(controller.dispose);

    await controller.startAfterAuthentication();
    messaging.tokenRefreshController.add('refreshed-token');
    await Future<void>.delayed(Duration.zero);

    expect(repository.tokens, ['current-token', 'refreshed-token']);
    await controller.endSession();
    expect(repository.removedTokens, ['current-token', 'refreshed-token']);
    expect(messaging.removed, isTrue);
    expect(repository.platforms, [
      DevicePlatform.android,
      DevicePlatform.android,
    ]);
  });

  test('앱이 켜져 있을 때 받은 푸시의 대상 정보를 그대로 전달한다', () async {
    final messaging = _FakeFcmMessagingService();
    final received = <FcmNotificationData>[];
    final controller = FcmRegistrationController(
      permissionService: _FakeNotificationPermissionService(),
      messagingService: messaging,
      deviceTokenRepository: _FakeDeviceTokenRepository(),
      notificationRepository: _FakeNotificationRepository(),
      tokenStorage: _FakeTokenStorage(accessToken: 'access-token'),
      onForegroundMessage: received.add,
      onNotificationOpened: (_, _) {},
    );
    addTearDown(controller.dispose);

    await controller.startAfterAuthentication();
    messaging.foregroundMessageController.add(
      const FcmNotificationData(
        notificationId: 'notification-id',
        type: 'VALIDATION_PASSED',
        targetType: 'PHOTO',
        targetId: 'photo-id',
      ),
    );
    await Future<void>.delayed(Duration.zero);

    expect(received.single.type, 'VALIDATION_PASSED');
    expect(received.single.targetType, 'PHOTO');
    expect(received.single.targetId, 'photo-id');
  });

  test('푸시 언어를 함께 보내고, 언어가 바뀌면 같은 토큰을 새 언어로 다시 등록한다', () async {
    var language = 'ko';
    final repository = _FakeDeviceTokenRepository();
    final controller = FcmRegistrationController(
      permissionService: _FakeNotificationPermissionService(),
      messagingService: _FakeFcmMessagingService(),
      deviceTokenRepository: repository,
      notificationRepository: _FakeNotificationRepository(),
      tokenStorage: _FakeTokenStorage(accessToken: 'access-token'),
      onForegroundMessage: (_) {},
      onNotificationOpened: (_, _) {},
      languageCode: () => language,
    );
    addTearDown(controller.dispose);

    await controller.startAfterAuthentication();
    language = 'ja';
    await controller.onLanguageChanged();

    expect(repository.tokens, ['current-token', 'current-token']);
    expect(repository.locales, ['ko', 'ja']);
  });

  test('푸시 등록을 시작하기 전에는 언어가 바뀌어도 등록하지 않는다', () async {
    final repository = _FakeDeviceTokenRepository();
    final controller = FcmRegistrationController(
      permissionService: _FakeNotificationPermissionService(),
      messagingService: _FakeFcmMessagingService(),
      deviceTokenRepository: repository,
      notificationRepository: _FakeNotificationRepository(),
      tokenStorage: _FakeTokenStorage(accessToken: 'access-token'),
      onForegroundMessage: (_) {},
      onNotificationOpened: (_, _) {},
      languageCode: () => 'en',
    );
    addTearDown(controller.dispose);

    await controller.onLanguageChanged();

    expect(repository.tokens, isEmpty);
  });

  testWidgets('화면 언어가 바뀌면 푸시 토큰을 그 언어로 다시 등록한다', (tester) async {
    final repository = _FakeDeviceTokenRepository();
    final container = ProviderContainer(
      overrides: [
        fcmRegistrationControllerProvider.overrideWithValue(
          FcmRegistrationController(
            permissionService: _FakeNotificationPermissionService(),
            messagingService: _FakeFcmMessagingService(),
            deviceTokenRepository: repository,
            notificationRepository: _FakeNotificationRepository(),
            tokenStorage: _FakeTokenStorage(accessToken: 'access-token'),
            onForegroundMessage: (_) {},
            onNotificationOpened: (_, _) {},
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    Widget app(Locale locale) => UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: locale,
        supportedLocales: dalmSupportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) {
          DalmL10n.current = context.l10n;
          return LanguageChangeSync(child: child!);
        },
        home: const SizedBox(),
      ),
    );

    await tester.pumpWidget(app(const Locale('ko')));
    await container
        .read(fcmRegistrationControllerProvider)
        .startAfterAuthentication();
    expect(repository.locales, ['ko']);

    // 같은 언어로 다시 그려도 등록하지 않는다.
    await tester.pumpWidget(app(const Locale('ko')));
    await tester.pump();
    expect(repository.locales, ['ko']);

    await tester.pumpWidget(app(const Locale('en')));
    await tester.pump();
    await tester.pump();
    expect(repository.tokens, ['current-token', 'current-token']);
    expect(repository.locales, ['ko', 'en']);
  });

  test('로그아웃 상태에서는 FCM 토큰을 등록하지 않는다', () async {
    final repository = _FakeDeviceTokenRepository();
    final controller = FcmRegistrationController(
      permissionService: _FakeNotificationPermissionService(),
      messagingService: _FakeFcmMessagingService(),
      deviceTokenRepository: repository,
      notificationRepository: _FakeNotificationRepository(),
      tokenStorage: _FakeTokenStorage(accessToken: null),
      onForegroundMessage: (_) {},
      onNotificationOpened: (_, _) {},
    );
    addTearDown(controller.dispose);

    await controller.startAfterAuthentication();

    expect(repository.tokens, isEmpty);
  });

  test('앱을 연 알림은 권한 확인과 읽음 처리를 기다리지 않고 한 번만 전한다', () async {
    final opened = <(String?, bool)>[];
    final permission = _FakeNotificationPermissionService()
      ..pending = Completer<AppNotificationPermissionStatus>();
    final notifications = _FakeNotificationRepository()
      ..pendingRead = Completer<Never>();
    final messaging = _FakeFcmMessagingService()
      ..initialNotification = const FcmNotificationData(
        notificationId: 'n-1',
        type: 'MATCH_CREATED',
        targetType: 'MATCH',
        targetId: 'm-1',
      );
    final controller = FcmRegistrationController(
      permissionService: permission,
      messagingService: messaging,
      deviceTokenRepository: _FakeDeviceTokenRepository(),
      notificationRepository: notifications,
      tokenStorage: _FakeTokenStorage(accessToken: 'access-token'),
      onForegroundMessage: (_) {},
      onNotificationOpened: (data, isInitial) =>
          opened.add((data.targetId, isInitial)),
    );
    addTearDown(controller.dispose);

    await controller.checkInitialNotification();
    expect(opened, [('m-1', true)]);
    expect(notifications.readIds, ['n-1']);

    // 이어서 등록을 시작해도 같은 알림을 다시 열지 않는다.
    final registration = controller.startAfterAuthentication();
    permission.pending!.complete(AppNotificationPermissionStatus.authorized);
    await registration;
    expect(opened, hasLength(1));

    // 확인을 마친 뒤 누른 알림은 그대로 받는다.
    messaging.notificationOpenedController.add(
      const FcmNotificationData(
        notificationId: 'n-2',
        type: 'MATCH_CREATED',
        targetType: 'MATCH',
        targetId: 'm-2',
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(opened.last, ('m-2', false));
    expect(opened, hasLength(2));
  });

  group('앱으로 돌아왔을 때', () {
    late _FakeNotificationPermissionService permission;
    late _FakeFcmMessagingService messaging;
    late _FakeDeviceTokenRepository repository;

    /// 앱처럼 provider로 푸시를 시작한다.
    Future<void> start(WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          notificationPermissionServiceProvider.overrideWithValue(permission),
          fcmMessagingServiceProvider.overrideWithValue(messaging),
          deviceTokenRepositoryProvider.overrideWithValue(repository),
          notificationRepositoryProvider.overrideWithValue(
            _FakeNotificationRepository(),
          ),
          tokenStorageProvider.overrideWithValue(
            _FakeTokenStorage(accessToken: 'access-token'),
          ),
        ],
      );
      addTearDown(container.dispose);
      await container.read(startFcmRegistrationProvider)();
    }

    Future<void> leaveAndReturn(WidgetTester tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
    }

    setUp(() {
      permission = _FakeNotificationPermissionService();
      messaging = _FakeFcmMessagingService();
      repository = _FakeDeviceTokenRepository();
    });

    testWidgets('휴대폰 설정에서 알림을 켰으면 묻지 않고 토큰을 등록한다', (tester) async {
      permission.status = AppNotificationPermissionStatus.denied;
      await start(tester);
      await leaveAndReturn(tester);
      expect(repository.tokens, isEmpty);

      permission.status = AppNotificationPermissionStatus.authorized;
      await leaveAndReturn(tester);
      expect(repository.tokens, ['current-token']);
      // 토큰 갱신도 이때부터 듣는다.
      messaging.tokenRefreshController.add('refreshed-token');
      await tester.pump();
      expect(repository.tokens, ['current-token', 'refreshed-token']);
      expect(permission.requestCount, 1);
    });

    testWidgets('한 번 등록했으면 권한도 토큰도 다시 확인하지 않는다', (tester) async {
      await start(tester);
      await leaveAndReturn(tester);
      await leaveAndReturn(tester);

      expect(repository.tokens, ['current-token']);
      expect(permission.requestCount, 1);
      expect(permission.checkCount, 0);
    });

    testWidgets('연결이 끊겨 등록하지 못했으면 돌아왔을 때 다시 등록한다', (tester) async {
      repository.fail = true;
      await start(tester);
      expect(repository.tokens, isEmpty);

      repository.fail = false;
      await leaveAndReturn(tester);
      expect(repository.tokens, ['current-token']);
      expect(permission.requestCount, 1);
    });
  });
}

final class _FakeNotificationPermissionService
    implements NotificationPermissionService {
  /// 있으면 사용자가 권한 창에 답할 때까지처럼 기다린다.
  Completer<AppNotificationPermissionStatus>? pending;

  var status = AppNotificationPermissionStatus.authorized;
  int requestCount = 0;
  int checkCount = 0;

  @override
  Future<AppNotificationPermissionStatus> getPermissionStatus() async {
    checkCount++;
    return status;
  }

  @override
  Future<AppNotificationPermissionStatus> requestPermission() async {
    requestCount++;
    if (pending case final pending?) return pending.future;
    return status;
  }

  @override
  Future<bool> openSettings() async => true;
}

final class _FakeFcmMessagingService implements FcmMessagingService {
  @override
  Future<void> removeRegistration() async => removed = true;

  bool removed = false;
  FcmNotificationData? initialNotification;

  final tokenRefreshController = StreamController<String>.broadcast();
  final foregroundMessageController =
      StreamController<FcmNotificationData>.broadcast();
  final notificationOpenedController =
      StreamController<FcmNotificationData>.broadcast();

  @override
  DevicePlatform? get currentPlatform => DevicePlatform.android;

  @override
  Future<String?> getToken() async => 'current-token';

  @override
  Stream<FcmNotificationData> get onForegroundMessage =>
      foregroundMessageController.stream;

  @override
  Stream<FcmNotificationData> get onNotificationOpened =>
      notificationOpenedController.stream;

  @override
  Future<FcmNotificationData?> getInitialNotification() async =>
      initialNotification;

  @override
  Stream<String> get onTokenRefresh => tokenRefreshController.stream;
}

final class _FakeNotificationRepository implements NotificationRepository {
  final readIds = <String>[];

  /// 있으면 읽음 처리가 끝나지 않은 채로 둔다.
  Completer<Never>? pendingRead;

  @override
  Future<Never> getNotifications({
    bool unreadOnly = false,
    int size = 20,
    String? cursor,
  }) => throw UnimplementedError();

  @override
  Future<Never> markAsRead(String notificationId) {
    readIds.add(notificationId);
    return pendingRead?.future ?? (throw UnimplementedError());
  }

  @override
  Future<void> deleteNotification(String notificationId) async {}

  @override
  Future<void> markAllAsRead() => throw UnimplementedError();
}

final class _FakeDeviceTokenRepository implements DeviceTokenRepository {
  final tokens = <String>[];
  bool fail = false;
  final removedTokens = <String>[];

  @override
  Future<void> unregisterDeviceToken(String token) async =>
      removedTokens.add(token);
  final platforms = <DevicePlatform>[];
  final locales = <String>[];

  @override
  Future<void> registerDeviceToken({
    required String token,
    required DevicePlatform platform,
    required String locale,
  }) async {
    if (fail) throw StateError('연결 끊김');
    tokens.add(token);
    platforms.add(platform);
    locales.add(locale);
  }
}

final class _FakeTokenStorage implements TokenStorage {
  _FakeTokenStorage({required this.accessToken});

  String? accessToken;

  @override
  Future<void> clearTokens() async {
    accessToken = null;
  }

  @override
  Future<String?> readAccessToken() async => accessToken;

  @override
  Future<String?> readRefreshToken() async => null;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    this.accessToken = accessToken;
  }
}
