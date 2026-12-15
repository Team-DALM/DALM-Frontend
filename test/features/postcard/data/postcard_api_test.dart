import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dalm/features/match/data/datasources/match_remote_data_source.dart';
import 'package:dalm/features/postcard/data/datasources/postcard_remote_data_source.dart';
import 'package:dalm/features/postcard/data/dio_postcard_repository.dart';
import 'package:dalm/features/postcard/domain/postcard_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('매칭 상세에서 정확한 두 이미지 필드를 읽는다', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/v1/'));
    dio.httpClientAdapter = _FakeHttpClientAdapter((options) {
      expect(options.method, 'GET');
      expect(options.uri.path, '/v1/matches/match-1');

      return _jsonResponse(200, {
        'data': {
          'id': 'match-1',
          'my_photo': {
            'id': 'my-photo-1',
            'image_url': '/images/mine.jpg',
            'registered_at': '2026-11-30T06:00:00Z',
            'deleted': false,
          },
          'partner_photo': {
            'id': 'partner-photo-1',
            'image_url': '/images/partner.jpg',
            'registered_at': '2026-11-30T06:00:00Z',
            'deleted': false,
          },
          'partner': {
            'id': 'partner-1',
            'nickname': '평범한 여행자 41',
            'profile_image_url': null,
          },
          'partner_language': 'ja',
        },
        'error': null,
      });
    });

    final result = await DioMatchRemoteDataSource(dio)
        .getMatchDetail('match-1');

    expect(result.matchId, 'match-1');
    expect(result.myImageUrl, '/images/mine.jpg');
    expect(result.partnerImageUrl, '/images/partner.jpg');
    expect(result.partnerPhoto.id, 'partner-photo-1');
    expect(result.partner?.nickname, '평범한 여행자 41');
    expect(result.partnerLanguage, 'ja');

    dio.close(force: true);
  });

  test('엽서 발송 요청과 201 응답을 정확하게 처리한다', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/v1/'));
    dio.httpClientAdapter = _FakeHttpClientAdapter((options) {
      expect(options.method, 'POST');
      expect(options.uri.path, '/v1/matches/match-1/postcards');
      expect(options.data, {'content': '안녕하세요'});
      expect(options.headers['Idempotency-Key'], 'idempotency-key');

      return _jsonResponse(201, {
        'data': {
          'id': 'postcard-1',
          'match_id': 'match-1',
          'sender': {
            'id': 'sender-1',
            'nickname': '보낸 사람',
            'profile_image_url': null,
          },
          'receiver': {
            'id': 'receiver-1',
            'nickname': '받는 사람',
            'profile_image_url': '/profiles/receiver.jpg',
          },
          'content': '안녕하세요',
          'is_read': false,
          'read_at': null,
          'sent_at': '2026-11-30T06:00:00Z',
          'moment_thumbnail_url': '/images/thumbnail.jpg',
        },
        'error': null,
      });
    });

    final result = await DioPostcardRemoteDataSource(dio).sendPostcard(
      matchId: 'match-1',
      content: '안녕하세요',
      idempotencyKey: 'idempotency-key',
    );

    expect(result.id, 'postcard-1');
    expect(result.sender.profileImageUrl, isNull);
    expect(result.receiver.profileImageUrl, '/profiles/receiver.jpg');
    expect(result.readAt, isNull);

    dio.close(force: true);
  });

  test('받은 엽서의 원문 언어·번역·번역 상태를 읽는다', () async {
    Map<String, dynamic> postcard(String id, Map<String, dynamic> extra) => {
      'id': id,
      'match_id': 'match-1',
      'sender': {'id': 'partner', 'nickname': '상대'},
      'receiver': {'id': 'me', 'nickname': '나'},
      'content': '雨上がりの路地',
      'is_read': false,
      'read_at': null,
      'sent_at': '2026-12-15T06:00:00Z',
      'moment_thumbnail_url': '/images/thumbnail.jpg',
      ...extra,
    };
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/v1/'));
    dio.httpClientAdapter = _FakeHttpClientAdapter((options) {
      expect(options.uri.path, '/v1/postcards/received');
      return _jsonResponse(200, {
        'data': {
          'has_next': false,
          'next_cursor': null,
          'items': [
            postcard('done', {
              'source_language': 'ja',
              'translated_content': '비가 갠 골목',
              'translation_status': 'COMPLETED',
            }),
            postcard('pending', {
              'source_language': 'ja',
              'translated_content': null,
              'translation_status': 'PENDING',
            }),
            // 번역이 비어 오면 원문을 보여 준다.
            postcard('blank', {
              'translated_content': '  ',
              'translation_status': 'COMPLETED',
            }),
            // 옛 서버: 번역 필드가 없다.
            postcard('old', {}),
          ],
        },
        'error': null,
      });
    });

    final page = await DioPostcardRepository(dio).list(PostcardFolder.received);
    final [done, pending, blank, old] = page.items;

    expect(done.sourceLanguage, 'ja');
    expect(done.isTranslated, isTrue);
    expect(done.displayContent, '비가 갠 골목');
    expect(done.content, '雨上がりの路地');
    expect(pending.translationStatus, PostcardTranslationStatus.pending);
    expect(pending.displayContent, '雨上がりの路地');
    expect(blank.isTranslated, isFalse);
    expect(blank.displayContent, '雨上がりの路地');
    expect(old.translationStatus, PostcardTranslationStatus.notNeeded);
    expect(old.sourceLanguage, isNull);

    dio.close(force: true);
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
