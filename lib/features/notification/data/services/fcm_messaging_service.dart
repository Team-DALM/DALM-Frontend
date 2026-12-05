import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';

import '../../domain/entities/device_platform.dart';

abstract interface class FcmMessagingService {
  Future<String?> getToken();

  Stream<String> get onTokenRefresh;

  Stream<void> get onForegroundMessage;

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
  DevicePlatform? get currentPlatform {
    if (Platform.isAndroid) return DevicePlatform.android;
    if (Platform.isIOS) return DevicePlatform.ios;
    return null;
  }
}
