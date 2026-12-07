import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dalm/features/notification/data/datasources/notification_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('알림 목록 조회, 읽음 처리와 삭제 API를 올바르게 호출한다', () async {
    var requestCount = 0;
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/v1/'));
    addTearDown(() => dio.close(force: true));
    dio.httpClientAdapter = _FakeHttpClientAdapter((options) {
      requestCount++;

      if (options.method == 'GET') {
        expect(options.uri.path, '/v1/notifications');
        expect(options.uri.queryParameters, {
          'size': '20',
          'unread_only': 'true',
          'cursor': 'next-cursor',
        });

        return _jsonResponse(200, {
          'data': {
            'items': [_notificationJson(isRead: false)],
            'unread_count': 1,
            'next_cursor': null,
            'has_next': false,
          },
          'error': null,
        });
      }

      if (options.method == 'DELETE') {
        expect(options.uri.path, '/v1/notifications/notification-id');
        return ResponseBody.fromString('', 204);
      }

      if (options.uri.path.endsWith('/read-all')) {
        expect(options.method, 'PATCH');
        return ResponseBody.fromString('', 204);
      }

      expect(options.method, 'PATCH');
      expect(options.uri.path, '/v1/notifications/notification-id/read');
      return _jsonResponse(200, {
        'data': _notificationJson(isRead: true),
        'error': null,
      });
    });

    final dataSource = DioNotificationRemoteDataSource(dio);

    final list = await dataSource.getNotifications(
      unreadOnly: true,
      cursor: 'next-cursor',
    );
    final read = await dataSource.markAsRead('notification-id');
    await dataSource.markAllAsRead();
    await dataSource.deleteNotification('notification-id');

    expect(list.items.single.id, 'notification-id');
    expect(list.unreadCount, 1);
    expect(read.isRead, isTrue);
    expect(requestCount, 4);
  });
}

Map<String, dynamic> _notificationJson({required bool isRead}) {
  return {
    'id': 'notification-id',
    'type': 'POSTCARD_RECEIVED',
    'title': '새 엽서가 도착했어요',
    'message': '당신의 순간에 따뜻한 답장이 도착했어요.',
    'target_type': 'POSTCARD',
    'target_id': 'postcard-id',
    'is_read': isRead,
    'created_at': '2026-12-05T12:00:00Z',
  };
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

ResponseBody _jsonResponse(int statusCode, Map<String, dynamic> body) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}
