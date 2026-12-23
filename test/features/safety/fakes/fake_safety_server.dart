import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

typedef FakeReply = ({int status, Object? body});

/// 서버의 목록 응답과 같은 모양.
FakeReply page(List<Object?> items, {String? next}) => (
  status: 200,
  body: {
    'data': {
      'items': items,
      'total_count': items.length,
      'next_cursor': next,
      'has_next': next != null,
    },
    'error': null,
  },
);

FakeReply ok(Object? data) =>
    (status: 200, body: {'data': data, 'error': null});

FakeReply failure(int status, String message) => (
  status: status,
  body: {
    'data': null,
    'error': {'code': 'TEST', 'message': message, 'request_id': 'req-1'},
  },
);

const noContent = (status: 204, body: null);

/// 요청을 기록하고 [handler]가 정한 응답을 돌려주는 가짜 서버.
final class FakeSafetyServer implements HttpClientAdapter {
  FakeSafetyServer(this.handler);

  FutureOr<FakeReply> Function(RequestOptions request) handler;
  final requests = <RequestOptions>[];

  /// `GET blocks`처럼 적은 요청 목록.
  List<String> get log => [
    for (final request in requests) '${request.method} ${request.path}',
  ];

  late final dio = Dio(BaseOptions(baseUrl: 'https://example.com/v1/'))
    ..httpClientAdapter = this;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final reply = await handler(options);
    if (reply.body == null) return ResponseBody.fromString('', reply.status);
    return ResponseBody.fromString(
      jsonEncode(reply.body),
      reply.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, Object?> blockedUserJson(String id, String nickname) => {
  'user': {'id': id, 'nickname': nickname, 'profile_image_url': null},
  'blocked_at': '2026-11-30T06:00:00Z',
};

Map<String, Object?> hiddenMomentJson(String matchId, {String? title}) => {
  'photo_id': 'photo-$matchId',
  'image_url': 'https://example.com/$matchId.jpg',
  'ai_title': title,
  'status': 'MATCHED',
  'registered_at': '2026-11-20T06:00:00Z',
  'search_expires_at': null,
  'remaining_days': null,
  'match_id': matchId,
  'matched_at': '2026-11-21T06:00:00Z',
  'hidden': true,
  'postcard_permission': 'CAN_SEND',
};

Map<String, Object?> postcardJson(
  String id, {
  required String sentAt,
  String content = '안녕하세요',
}) => {
  'id': id,
  'match_id': 'match-1',
  'sender': {'id': 'user-1', 'nickname': '보낸 이'},
  'receiver': {'id': 'user-2', 'nickname': '받은 이'},
  'content': content,
  'is_read': true,
  'sent_at': sentAt,
  'moment_thumbnail_url': 'https://example.com/$id.jpg',
};

Map<String, Object?> reportJson(
  String id, {
  String status = 'PENDING',
  String? detail,
}) => {
  'id': id,
  'target_type': 'PHOTO',
  'target_id': 'photo-1',
  'reason_code': 'INAPPROPRIATE_PHOTO',
  'status': status,
  'created_at': '2026-11-30T06:00:00Z',
  'detail': detail,
};
