import 'dart:async';

import '../../../../core/storage/token_storage.dart';
import '../../data/services/fcm_messaging_service.dart';
import '../../data/services/notification_permission_service.dart';
import '../../domain/repositories/device_token_repository.dart';

final class FcmRegistrationController {
  FcmRegistrationController({
    required NotificationPermissionService permissionService,
    required FcmMessagingService messagingService,
    required DeviceTokenRepository deviceTokenRepository,
    required TokenStorage tokenStorage,
    required void Function() onForegroundMessage,
  }) : _permissionService = permissionService,
       _messagingService = messagingService,
       _deviceTokenRepository = deviceTokenRepository,
       _tokenStorage = tokenStorage,
       _onForegroundMessage = onForegroundMessage;

  final NotificationPermissionService _permissionService;
  final FcmMessagingService _messagingService;
  final DeviceTokenRepository _deviceTokenRepository;
  final TokenStorage _tokenStorage;
  final void Function() _onForegroundMessage;

  StreamSubscription<String>? _tokenRefreshSubscription;
  StreamSubscription<void>? _foregroundMessageSubscription;
  var _isStarting = false;

  Future<void> startAfterAuthentication() async {
    if (_isStarting) return;
    _isStarting = true;

    try {
      if (!await _isAuthenticated()) return;

      final permission = await _permissionService.requestPermission();
      final canReceiveNotifications =
          permission == AppNotificationPermissionStatus.authorized ||
          permission == AppNotificationPermissionStatus.provisional;

      if (!canReceiveNotifications) return;

      await _registerCurrentToken();
      _listenForTokenRefresh();
      _listenForForegroundMessages();
    } on Object {
      // FCM 등록 실패가 로그인과 앱 진입을 막지 않도록 한다.
    } finally {
      _isStarting = false;
    }
  }

  Future<void> _registerCurrentToken() async {
    final token = await _messagingService.getToken();
    if (token == null || token.isEmpty) return;

    await _registerToken(token);
  }

  Future<void> _registerToken(String token) async {
    if (!await _isAuthenticated()) return;

    final platform = _messagingService.currentPlatform;
    if (platform == null) return;

    await _deviceTokenRepository.registerDeviceToken(
      token: token,
      platform: platform,
    );
  }

  void _listenForTokenRefresh() {
    _tokenRefreshSubscription ??= _messagingService.onTokenRefresh.listen((
      token,
    ) async {
      try {
        await _registerToken(token);
      } on Object {
        // 다음 토큰 갱신 또는 로그인 복원 시 다시 등록한다.
      }
    });
  }

  void _listenForForegroundMessages() {
    _foregroundMessageSubscription ??= _messagingService.onForegroundMessage
        .listen((_) => _onForegroundMessage());
  }

  Future<bool> _isAuthenticated() async {
    final accessToken = await _tokenStorage.readAccessToken();
    return accessToken != null && accessToken.isNotEmpty;
  }

  Future<void> dispose() async {
    await _tokenRefreshSubscription?.cancel();
    await _foregroundMessageSubscription?.cancel();
  }
}
