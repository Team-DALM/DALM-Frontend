import 'dart:convert';
import 'dart:typed_data';

import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/features/moment/data/repositories/moment_management_repository_impl.dart';
import 'package:dalm/features/moment/domain/entities/moment_management.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('결과 알림 두 종류만 변경하고 다른 설정은 보내지 않는다', () async {
    final adapter = _Adapter({'data': _settings(false), 'error': null});
    final dio = _dio(adapter);
    addTearDown(dio.close);
    final result = await MomentManagementRepositoryImpl(dio)
        .setSearchNotifications(false);
    expect(adapter.request?.method, 'PATCH');
    expect(adapter.request?.uri.path, '/v1/notification-settings');
    expect(adapter.request?.data, {
      'match_enabled': false,
      'search_expired_enabled': false,
    });
    expect(result.enabled, isFalse);
  });

  test('서버의 서로 다른 알림 설정을 그대로 읽는다', () async {
    final adapter = _Adapter({
      'data': {..._settings(true), 'search_expired_enabled': false},
      'error': null,
    });
    final dio = _dio(adapter);
    addTearDown(dio.close);
    final result = await MomentManagementRepositoryImpl(dio)
        .getSearchNotifications();
    expect(adapter.request?.method, 'GET');
    expect(result.matchEnabled, isTrue);
    expect(result.searchExpiredEnabled, isFalse);
    expect(result.isMixed, isTrue);
  });

  test('개별 알림 설정 필드만 변경한다', () async {
    final adapter = _Adapter({
      'data': {..._settings(true), 'postcard_enabled': false},
      'error': null,
    });
    final dio = _dio(adapter);
    addTearDown(dio.close);

    final result = await MomentManagementRepositoryImpl(dio)
        .setNotificationSetting(NotificationSetting.postcard, false);

    expect(adapter.request?.method, 'PATCH');
    expect(adapter.request?.data, {'postcard_enabled': false});
    expect(result.postcardEnabled, isFalse);
  });

  test('사진 삭제는 DELETE 요청과 204 성공 응답을 사용한다', () async {
    final adapter = _Adapter(null, status: 204);
    final dio = _dio(adapter);
    addTearDown(dio.close);
    await MomentManagementRepositoryImpl(dio).deletePhoto('photo-1');
    expect(adapter.request?.method, 'DELETE');
    expect(adapter.request?.uri.path, '/v1/photos/photo-1');
    expect(adapter.request?.data, isNull);
  });

  test('삭제 실패는 오류로 전달하고 등록 가능 여부는 서버 값을 읽는다', () async {
    final adapter = _Adapter({
      'error': {'code': 'CONFLICT', 'message': '사진 상태가 변경되었습니다.'},
    }, status: 409);
    final dio = _dio(adapter);
    addTearDown(dio.close);
    final repository = MomentManagementRepositoryImpl(dio);
    await expectLater(
      repository.deletePhoto('photo-1'),
      throwsA(
        isA<NetworkException>().having((e) => e.statusCode, 'status', 409),
      ),
    );
    adapter.status = 200;
    adapter.body = {
      'data': {'can_register': true, 'photo': null},
      'error': null,
    };
    expect(await repository.canRegisterToday(), isTrue);
    expect(adapter.request?.uri.path, '/v1/photos/today');
  });
}

Map<String, dynamic> _settings(bool enabled) => {
  'validation_enabled': true,
  'match_enabled': enabled,
  'postcard_enabled': true,
  'search_expired_enabled': enabled,
  'system_enabled': true,
};
Dio _dio(_Adapter adapter) =>
    Dio(BaseOptions(baseUrl: 'https://example.com/v1/'))
      ..httpClientAdapter = adapter;

final class _Adapter implements HttpClientAdapter {
  _Adapter(this.body, {this.status = 200});
  Map<String, dynamic>? body;
  int status;
  RequestOptions? request;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    return ResponseBody.fromString(
      body == null ? '' : jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
