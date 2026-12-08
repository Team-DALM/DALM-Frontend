import 'package:dalm/features/safety/domain/entities/report.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dalm/features/safety/data/datasources/safety_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('사용자 차단 요청의 경로와 204 응답을 처리한다', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/v1/'));
    dio.httpClientAdapter = _FakeHttpClientAdapter((options) {
      expect(options.method, 'POST');
      expect(options.uri.path, '/v1/blocks/user-1');

      return ResponseBody.fromString('', 204);
    });

    await DioSafetyRemoteDataSource(dio).blockUser('user-1');
    dio.close(force: true);
  });

  for (final (type, value, reason) in [
    (ReportTargetType.photo, 'PHOTO', 'INAPPROPRIATE_PHOTO'),
    (ReportTargetType.postcard, 'POSTCARD', 'OFFENSIVE_POSTCARD'),
    (ReportTargetType.user, 'USER', 'HATE_OR_DISCRIMINATION'),
  ]) {
    test('$value 신고 요청과 201 응답을 처리한다', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://example.com/v1/'));
      dio.httpClientAdapter = _FakeHttpClientAdapter((options) {
        expect(options.method, 'POST');
        expect(options.uri.path, '/v1/reports');
        expect(options.data, {
          'target_type': value,
          'target_id': 'target-1',
          'reason_code': reason,
          'detail': '신고 상세',
        });

        return _jsonResponse(201, {
          'data': {
            'id': 'report-1',
            'target_type': value,
            'target_id': 'target-1',
            'reason_code': reason,
            'status': 'PENDING',
            'created_at': '2026-11-30T06:00:00Z',
          },
          'error': null,
        });
      });

      final report = await DioSafetyRemoteDataSource(dio).report(
        targetType: type,
        targetId: 'target-1',
        reasonCode: reason,
        detail: '신고 상세',
      );

      expect(report.id, 'report-1');
      expect(report.targetId, 'target-1');
      expect(report.targetType, value);
      dio.close(force: true);
    });
  }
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
