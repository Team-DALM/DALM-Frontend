import '../../domain/entities/device_platform.dart';

final class DeviceTokenRequestDto {
  const DeviceTokenRequestDto({
    required this.token,
    required this.platform,
    required this.locale,
  });

  factory DeviceTokenRequestDto.fromDomain({
    required String token,
    required DevicePlatform platform,
    required String locale,
  }) {
    return DeviceTokenRequestDto(
      token: token,
      locale: locale,
      platform: switch (platform) {
        DevicePlatform.android => 'ANDROID',
        DevicePlatform.ios => 'IOS',
      },
    );
  }

  final String token;
  final String platform;

  /// 푸시 알림을 쓸 언어(`ko`·`en`·`ja`). 푸시는 요청 헤더가 없어서
  /// 서버가 토큰마다 저장해 두고 그 언어로 보낸다.
  final String locale;

  Map<String, dynamic> toJson() {
    return {'token': token, 'platform': platform, 'locale': locale};
  }
}
