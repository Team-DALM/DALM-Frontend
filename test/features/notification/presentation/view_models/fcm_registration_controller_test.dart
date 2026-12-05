import 'dart:async';

import 'package:dalm/core/storage/token_storage.dart';
import 'package:dalm/features/notification/data/services/fcm_messaging_service.dart';
import 'package:dalm/features/notification/data/services/notification_permission_service.dart';
import 'package:dalm/features/notification/domain/entities/device_platform.dart';
import 'package:dalm/features/notification/domain/repositories/device_token_repository.dart';
import 'package:dalm/features/notification/presentation/view_models/fcm_registration_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('로그인 상태에서 권한 허용 후 현재 토큰과 갱신 토큰을 등록한다', () async {
    final messaging = _FakeFcmMessagingService();
    final repository = _FakeDeviceTokenRepository();
    final controller = FcmRegistrationController(
      permissionService: _FakeNotificationPermissionService(),
      messagingService: messaging,
      deviceTokenRepository: repository,
      tokenStorage: _FakeTokenStorage(accessToken: 'access-token'),
      onForegroundMessage: () {},
    );
    addTearDown(controller.dispose);

    await controller.startAfterAuthentication();
    messaging.tokenRefreshController.add('refreshed-token');
    await Future<void>.delayed(Duration.zero);

    expect(repository.tokens, ['current-token', 'refreshed-token']);
    expect(repository.platforms, [
      DevicePlatform.android,
      DevicePlatform.android,
    ]);
  });

  test('로그아웃 상태에서는 FCM 토큰을 등록하지 않는다', () async {
    final repository = _FakeDeviceTokenRepository();
    final controller = FcmRegistrationController(
      permissionService: _FakeNotificationPermissionService(),
      messagingService: _FakeFcmMessagingService(),
      deviceTokenRepository: repository,
      tokenStorage: _FakeTokenStorage(accessToken: null),
      onForegroundMessage: () {},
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
  final tokenRefreshController = StreamController<String>.broadcast();
  final foregroundMessageController = StreamController<void>.broadcast();

  @override
  DevicePlatform? get currentPlatform => DevicePlatform.android;

  @override
  Future<String?> getToken() async => 'current-token';

  @override
  Stream<void> get onForegroundMessage => foregroundMessageController.stream;

  @override
  Stream<String> get onTokenRefresh => tokenRefreshController.stream;
}

final class _FakeDeviceTokenRepository implements DeviceTokenRepository {
  final tokens = <String>[];
  final platforms = <DevicePlatform>[];

  @override
  Future<void> registerDeviceToken({
    required String token,
    required DevicePlatform platform,
  }) async {
    tokens.add(token);
    platforms.add(platform);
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
