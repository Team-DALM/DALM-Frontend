import 'dart:async';

import '../../../../core/storage/token_storage.dart';
import '../../../../l10n/l10n.dart';
import '../../data/services/fcm_messaging_service.dart';
import '../../data/services/notification_permission_service.dart';
import '../../domain/repositories/device_token_repository.dart';
import '../../domain/repositories/notification_repository.dart';

final class FcmRegistrationController {
  FcmRegistrationController({
    required this._permissionService,
    required this._messagingService,
    required this._deviceTokenRepository,
    required this._notificationRepository,
    required this._tokenStorage,
    required this._onForegroundMessage,
    required this._onNotificationOpened,
    String Function()? languageCode,
  }) : _languageCode = languageCode ?? _currentLanguageCode;

  static String _currentLanguageCode() => DalmL10n.current.localeName;

  final NotificationPermissionService _permissionService;
  final FcmMessagingService _messagingService;
  final DeviceTokenRepository _deviceTokenRepository;
  final NotificationRepository _notificationRepository;
  final TokenStorage _tokenStorage;
  final void Function(FcmNotificationData data) _onForegroundMessage;
  final void Function(FcmNotificationData data, bool isInitial)
  _onNotificationOpened;

  /// 푸시 알림 언어. 기본은 지금 화면 언어.
  final String Function() _languageCode;

  StreamSubscription<String>? _tokenRefreshSubscription;
  StreamSubscription<void>? _foregroundMessageSubscription;
  StreamSubscription<FcmNotificationData>? _notificationOpenedSubscription;
  var _didCheckInitialNotification = false;
  var _isStarting = false;
  var _stopped = false;

  /// 알림 권한을 받아 토큰을 등록하기 시작했는지.
  var _registering = false;
  Future<void> _registration = Future<void>.value();
  final _deviceTokens = <String>{};

  Future<void> startAfterAuthentication() async {
    if (_isStarting || _stopped) return;
    _isStarting = true;

    try {
      if (_stopped || !await _isAuthenticated() || _stopped) return;

      final permission = await _permissionService.requestPermission();
      final canReceiveNotifications =
          permission == AppNotificationPermissionStatus.authorized ||
          permission == AppNotificationPermissionStatus.provisional;

      if (!canReceiveNotifications || _stopped) return;

      _registering = true;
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

  /// 화면 언어가 바뀌면 같은 토큰을 새 언어로 다시 등록해
  /// 다음 푸시부터 그 언어로 오게 한다.
  Future<void> onLanguageChanged() async {
    if (!_registering || _stopped) return;
    try {
      await _registerCurrentToken();
    } on Object {
      // 다음 로그인 복원이나 토큰 갱신 때 다시 등록된다.
    }
  }

  Future<void> _registerCurrentToken() async {
    if (_stopped) return;
    final token = await _messagingService.getToken();
    if (token == null || token.isEmpty) return;

    await _registerToken(token);
  }

  Future<void> _registerToken(String token) {
    final request = _registration.then((_) => _sendToken(token));
    _registration = request.then<void>((_) {}, onError: (Object _) {});
    return request;
  }

  Future<void> _sendToken(String token) async {
    if (_stopped || !await _isAuthenticated() || _stopped) return;

    final platform = _messagingService.currentPlatform;
    if (platform == null) return;

    _deviceTokens.add(token);
    await _deviceTokenRepository.registerDeviceToken(
      token: token,
      platform: platform,
      locale: _languageCode(),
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
        .listen(_onForegroundMessage);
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
    if (_stopped || !await _isAuthenticated() || _stopped) return;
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

  Future<void> endSession() async {
    await dispose();
    try {
      await _registration.timeout(const Duration(seconds: 5));
    } on TimeoutException {
      // Remove the local Firebase registration even if the API is offline.
    }
    await Future.wait([
      _messagingService.removeRegistration(),
      for (final token in _deviceTokens)
        _deviceTokenRepository
            .unregisterDeviceToken(token)
            .timeout(const Duration(seconds: 5)),
    ]);
  }

  Future<void> dispose() async {
    _stopped = true;
    await _tokenRefreshSubscription?.cancel();
    await _foregroundMessageSubscription?.cancel();
    await _notificationOpenedSubscription?.cancel();
  }
}
