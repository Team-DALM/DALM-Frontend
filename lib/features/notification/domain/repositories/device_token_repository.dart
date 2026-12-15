import '../entities/device_platform.dart';

abstract interface class DeviceTokenRepository {
  Future<void> unregisterDeviceToken(String token);

  Future<void> registerDeviceToken({
    required String token,
    required DevicePlatform platform,
    required String locale,
  });
}
