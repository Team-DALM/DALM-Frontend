import 'dart:async';

import '../../../../core/storage/token_storage.dart';
import '../../data/services/fcm_messaging_service.dart';
import '../../data/services/notification_permission_service.dart';
import '../../domain/repositories/device_token_repository.dart';
import '../../domain/repositories/notification_repository.dart';

final class FcmRegistrationController {
  FcmRegistrationController({
    required NotificationPermissionService permissionService,
    required FcmMessagingService messagingService,
    required DeviceTokenRepository deviceTokenRepository,
    required NotificationRepository notificationRepository,
    required TokenStorage tokenStorage,
    required void Function() onForegroundMessage,
    required void Function(FcmNotificationData data, bool isInitial)
    onNotificationOpened,
  }) : _permissionService = permissionService,
       _messagingService = messagingService,
       _deviceTokenRepository = deviceTokenRepository,
       _notificationRepository = notificationRepository,
       _tokenStorage = tokenStorage,
       _onForegroundMessage = onForegroundMessage,
       _onNotificationOpened = onNotificationOpened;

  final NotificationPermissionService _permissionService;
  final FcmMessagingService _messagingService;
  final DeviceTokenRepository _deviceTokenRepository;
  final NotificationRepository _notificationRepository;
  final TokenStorage _tokenStorage;
  final void Function() _onForegroundMessage;
  final void Function(FcmNotificationData data, bool isInitial)
  _onNotificationOpened;

  StreamSubscription<String>? _tokenRefreshSubscription;
  StreamSubscription<void>? _foregroundMessageSubscription;
  StreamSubscription<FcmNotificationData>? _notificationOpenedSubscription;
  var _didCheckInitialNotification = false;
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

      _listenForTokenRefresh();
      _listenForForegroundMessages();
      _listenForNotificationOpened();
      await _handleInitialNotification();
      await _registerCurrentToken();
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

  void _listenForNotificationOpened() {
    _notificationOpenedSubscription ??= _messagingService.onNotificationOpened
        .listen((data) => unawaited(_handleNotificationOpened(data)));
  }

  Future<void> _handleInitialNotification() async {
    if (_didCheckInitialNotification) return;
    _didCheckInitialNotification = true;

    final data = await _messagingService.getInitialNotification();
    if (data != null) await _handleNotificationOpened(data, isInitial: true);
  }

  Future<void> _handleNotificationOpened(
    FcmNotificationData data, {
    bool isInitial = false,
  }) async {
    _onNotificationOpened(data, isInitial);

    final notificationId = data.notificationId;
    if (notificationId != null && notificationId.isNotEmpty) {
      try {
        await _notificationRepository.markAsRead(notificationId);
      } on Object {
        // 읽음 처리 실패가 알림 대상 화면 이동을 막지 않도록 한다.
      }
    }

  }

  Future<bool> _isAuthenticated() async {
    final accessToken = await _tokenStorage.readAccessToken();
    return accessToken != null && accessToken.isNotEmpty;
  }

  Future<void> dispose() async {
    await _tokenRefreshSubscription?.cancel();
    await _foregroundMessageSubscription?.cancel();
    await _notificationOpenedSubscription?.cancel();
  }
}
