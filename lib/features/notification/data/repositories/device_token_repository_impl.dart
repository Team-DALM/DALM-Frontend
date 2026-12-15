import '../../domain/entities/device_platform.dart';
import '../../domain/repositories/device_token_repository.dart';
import '../datasources/device_token_remote_data_source.dart';
import '../dtos/device_token_request_dto.dart';

final class DeviceTokenRepositoryImpl implements DeviceTokenRepository {
  const DeviceTokenRepositoryImpl(this._remoteDataSource);

  final DeviceTokenRemoteDataSource _remoteDataSource;

  @override
  Future<void> unregisterDeviceToken(String token) =>
      _remoteDataSource.unregisterDeviceToken(token);

  @override
  Future<void> registerDeviceToken({
    required String token,
    required DevicePlatform platform,
    required String locale,
  }) {
    return _remoteDataSource.registerDeviceToken(
      DeviceTokenRequestDto.fromDomain(
        token: token,
        platform: platform,
        locale: locale,
      ),
    );
  }
}
