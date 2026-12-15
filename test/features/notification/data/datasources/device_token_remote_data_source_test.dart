import 'dart:async';
import 'dart:typed_data';

import 'package:dalm/features/notification/data/datasources/device_token_remote_data_source.dart';
import 'package:dalm/features/notification/data/dtos/device_token_request_dto.dart';
import 'package:dalm/features/notification/domain/entities/device_platform.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Android FCM 토큰을 푸시 언어와 함께 등록하고 204 응답을 파싱하지 않는다', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/v1/'));
    addTearDown(() => dio.close(force: true));
    dio.httpClientAdapter = _FakeHttpClientAdapter((options) {
      expect(options.method, 'POST');
      expect(options.uri.path, '/v1/device-tokens');
      expect(options.data, {
        'token': 'fcm-registration-token',
        'platform': 'ANDROID',
        'locale': 'ja',
      });

      return ResponseBody.fromString('', 204);
    });

    final dataSource = DioDeviceTokenRemoteDataSource(dio);
    final request = DeviceTokenRequestDto.fromDomain(
      token: 'fcm-registration-token',
      platform: DevicePlatform.android,
      locale: 'ja',
    );

    await dataSource.registerDeviceToken(request);
  });
}

typedef _RequestHandler = FutureOr<ResponseBody> Function(
  RequestOptions options,
);

final class _FakeHttpClientAdapter implements HttpClientAdapter {
  _FakeHttpClientAdapter(this._handler);

  final _RequestHandler _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await requestStream?.drain<void>();
    return _handler(options);
  }

  @override
  void close({bool force = false}) {}
}
