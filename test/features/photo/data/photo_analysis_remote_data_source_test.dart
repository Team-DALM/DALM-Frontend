import 'dart:convert';

import 'package:dalm/features/photo/data/datasources/photo_analysis_remote_data_source.dart';
import 'package:dalm/features/photo/domain/entities/photo_upload_status.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('사진 ID로 상태를 조회하고 공통 응답을 파싱한다', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/v1/'));
    dio.httpClientAdapter = _FakeHttpClientAdapter((options) {
      expect(options.method, 'GET');
      expect(options.uri.path, '/v1/photos/photo-id');

      return _jsonResponse(200, {
        'data': {
          'id': 'photo-id',
          'status': 'REJECTED',
          'rejection': {
            'code': 'TOO_BLURRY',
            'message': '사진이 너무 흐려요.',
          },
        },
        'error': null,
      });
    });
    final dataSource = DioPhotoAnalysisRemoteDataSource(dio);

    final result = await dataSource.getPhoto('photo-id');

    expect(result.status, PhotoUploadStatus.rejected);
    expect(result.rejectionCode, 'TOO_BLURRY');
    expect(result.rejectionMessage, '사진이 너무 흐려요.');
  });

  test('사진 ID로 삭제를 요청한다', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/v1/'));
    dio.httpClientAdapter = _FakeHttpClientAdapter((options) {
      expect(options.method, 'DELETE');
      expect(options.uri.path, '/v1/photos/photo-id');
      return ResponseBody.fromString('', 204);
    });
    final dataSource = DioPhotoAnalysisRemoteDataSource(dio);

    await dataSource.deletePhoto('photo-id');
  });
}

final class _FakeHttpClientAdapter implements HttpClientAdapter {
  const _FakeHttpClientAdapter(this._handler);

  final ResponseBody Function(RequestOptions options) _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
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
