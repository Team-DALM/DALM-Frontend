import 'dart:async';

import 'package:dalm/app/language_change_sync.dart';
import 'package:dalm/core/storage/token_storage.dart';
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
}

final class _FakeNotificationPermissionService
    implements NotificationPermissionService {
  @override
  Future<AppNotificationPermissionStatus> getPermissionStatus() async {
    return AppNotificationPermissionStatus.authorized;
  }

  @override
  Future<AppNotificationPermissionStatus> requestPermission() async {
    return AppNotificationPermissionStatus.authorized;
  }
}

final class _FakeFcmMessagingService implements FcmMessagingService {
  @override
  Future<void> removeRegistration() async => removed = true;

  bool removed = false;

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
  Future<FcmNotificationData?> getInitialNotification() async => null;

  @override
  Stream<String> get onTokenRefresh => tokenRefreshController.stream;
}

final class _FakeNotificationRepository implements NotificationRepository {
  @override
  Future<Never> getNotifications({
    bool unreadOnly = false,
    int size = 20,
    String? cursor,
  }) => throw UnimplementedError();

  @override
  Future<Never> markAsRead(String notificationId) => throw UnimplementedError();

  @override
  Future<void> deleteNotification(String notificationId) async {}

  @override
  Future<void> markAllAsRead() => throw UnimplementedError();
}

final class _FakeDeviceTokenRepository implements DeviceTokenRepository {
  final tokens = <String>[];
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
