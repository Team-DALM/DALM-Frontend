import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';

import '../../domain/entities/device_platform.dart';

final class FcmNotificationData {
  const FcmNotificationData({
    required this.notificationId,
    required this.type,
    required this.targetType,
    required this.targetId,
  });

  factory FcmNotificationData.fromMessage(RemoteMessage message) {
    final data = message.data;
    return FcmNotificationData(
      notificationId: data['notification_id'],
      type: data['type'] ?? '',
      targetType: data['target_type'],
      targetId: data['target_id'],
    );
  }

  final String? notificationId;
  final String type;
  final String? targetType;
  final String? targetId;
}

abstract interface class FcmMessagingService {
  Future<String?> getToken();

  Stream<String> get onTokenRefresh;

  Stream<void> get onForegroundMessage;

  Stream<FcmNotificationData> get onNotificationOpened;

  Future<FcmNotificationData?> getInitialNotification();

  DevicePlatform? get currentPlatform;
}

final class FirebaseFcmMessagingService implements FcmMessagingService {
  const FirebaseFcmMessagingService(this._messaging);

  final FirebaseMessaging _messaging;

  @override
  Future<String?> getToken() => _messaging.getToken();

  @override
  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;

  @override
  Stream<void> get onForegroundMessage =>
      FirebaseMessaging.onMessage.map((message) {});

  @override
  Stream<FcmNotificationData> get onNotificationOpened =>
      FirebaseMessaging.onMessageOpenedApp.map(FcmNotificationData.fromMessage);

  @override
  Future<FcmNotificationData?> getInitialNotification() async {
    final message = await _messaging.getInitialMessage();
    return message == null ? null : FcmNotificationData.fromMessage(message);
  }

  @override
  DevicePlatform? get currentPlatform {
    if (Platform.isAndroid) return DevicePlatform.android;
    if (Platform.isIOS) return DevicePlatform.ios;
    return null;
  }
}
