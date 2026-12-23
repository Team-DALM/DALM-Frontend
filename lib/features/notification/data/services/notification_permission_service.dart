import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:permission_handler/permission_handler.dart';

enum AppNotificationPermissionStatus {
  authorized,
  provisional,
  denied,
  notDetermined,
}

abstract interface class NotificationPermissionService {
  Future<AppNotificationPermissionStatus> requestPermission();

  Future<AppNotificationPermissionStatus> getPermissionStatus();

  /// 휴대폰 설정의 DALM 화면을 연다. 거절한 알림 권한은 그곳에서 켠다.
  Future<bool> openSettings();
}

final class FirebaseNotificationPermissionService
    implements NotificationPermissionService {
  const FirebaseNotificationPermissionService(this._messaging);

  final FirebaseMessaging _messaging;

  @override
  Future<AppNotificationPermissionStatus> requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    return _mapStatus(settings.authorizationStatus);
  }

  @override
  Future<AppNotificationPermissionStatus> getPermissionStatus() async {
    final settings = await _messaging.getNotificationSettings();

    return _mapStatus(settings.authorizationStatus);
  }

  @override
  Future<bool> openSettings() => openAppSettings();

  AppNotificationPermissionStatus _mapStatus(AuthorizationStatus status) {
    return switch (status) {
      AuthorizationStatus.authorized =>
        AppNotificationPermissionStatus.authorized,
      AuthorizationStatus.provisional =>
        AppNotificationPermissionStatus.provisional,
      AuthorizationStatus.denied || AuthorizationStatus.deniedPermanently =>
        AppNotificationPermissionStatus.denied,
      AuthorizationStatus.notDetermined =>
        AppNotificationPermissionStatus.notDetermined,
    };
  }
}
