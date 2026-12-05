import 'package:firebase_messaging/firebase_messaging.dart';

enum AppNotificationPermissionStatus {
  authorized,
  provisional,
  denied,
  notDetermined,
}

abstract interface class NotificationPermissionService {
  Future<AppNotificationPermissionStatus> requestPermission();

  Future<AppNotificationPermissionStatus> getPermissionStatus();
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
