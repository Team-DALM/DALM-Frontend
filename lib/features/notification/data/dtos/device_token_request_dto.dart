import '../../domain/entities/device_platform.dart';

final class DeviceTokenRequestDto {
  const DeviceTokenRequestDto({required this.token, required this.platform});

  factory DeviceTokenRequestDto.fromDomain({
    required String token,
    required DevicePlatform platform,
  }) {
    return DeviceTokenRequestDto(
      token: token,
      platform: switch (platform) {
        DevicePlatform.android => 'ANDROID',
        DevicePlatform.ios => 'IOS',
      },
    );
  }

  final String token;
  final String platform;

  Map<String, dynamic> toJson() {
    return {'token': token, 'platform': platform};
  }
}
