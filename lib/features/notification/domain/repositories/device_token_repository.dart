import '../entities/device_platform.dart';

abstract interface class DeviceTokenRepository {
  Future<void> registerDeviceToken({
    required String token,
    required DevicePlatform platform,
  });
}
