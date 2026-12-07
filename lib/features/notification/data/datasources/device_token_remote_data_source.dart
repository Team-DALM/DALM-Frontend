import 'package:dio/dio.dart';

import '../../../../core/network/execute_api_call.dart';
import '../dtos/device_token_request_dto.dart';

abstract interface class DeviceTokenRemoteDataSource {
  Future<void> registerDeviceToken(DeviceTokenRequestDto request);
  Future<void> unregisterDeviceToken(String token);
}

final class DioDeviceTokenRemoteDataSource
    implements DeviceTokenRemoteDataSource {
  const DioDeviceTokenRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<void> unregisterDeviceToken(String token) => executeApiCall(() async {
    await _dio.delete<void>('device-tokens', data: {'token': token});
  });

  @override
  Future<void> registerDeviceToken(DeviceTokenRequestDto request) {
    return executeApiCall(() async {
      await _dio.post<void>('device-tokens', data: request.toJson());
    });
  }
}
