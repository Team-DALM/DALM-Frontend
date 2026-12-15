import 'package:dio/dio.dart';
import 'package:dalm/l10n/l10n.dart';

import '../../../core/network/dto/api_response_dto.dart';
import '../../../core/network/execute_api_call.dart';
import '../domain/postcard_repository.dart';

final class DioPostcardRepository implements PostcardRepository {
  DioPostcardRepository(this._dio);

  final Dio _dio;

  @override
  Future<PostcardPage> list(
    PostcardFolder folder, {
    String? cursor,
    String? matchId,
  }) async {
    return _list(folder, cursor: cursor, hidden: false, matchId: matchId);
  }

  Future<PostcardPage> listHidden(PostcardFolder folder, {String? cursor}) {
    return _list(folder, cursor: cursor, hidden: true, size: 50);
  }

  Future<PostcardPage> _list(
    PostcardFolder folder, {
    String? cursor,
    required bool hidden,
    String? matchId,
    int size = 20,
  }) async {
    final data = await _request(
      'postcards/${folder.name}',
      query: {
        'size': size,
        'hidden': hidden,
        'cursor': ?cursor,
        'match_id': ?matchId,
      },
    );
    final nextCursor = data['has_next'] as bool
        ? data['next_cursor'] as String?
        : null;
    if (data['has_next'] == true &&
        (nextCursor == null || nextCursor == cursor || nextCursor.isEmpty)) {
      throw FormatException(DalmL10n.current.postcardListInvalidNextPage);
    }
    return PostcardPage(
      items: (data['items'] as List<dynamic>).map(_postcard).toList(),
      nextCursor: nextCursor,
    );
  }

  @override
  Future<Postcard> detail(String id) async =>
      _postcard(await _request('postcards/${Uri.encodeComponent(id)}'));

  @override
  Future<Postcard> markRead(String id) async => _postcard(
    await _request(
      'postcards/${Uri.encodeComponent(id)}/read',
      method: 'PATCH',
    ),
  );

  Future<Map<String, dynamic>> _request(
    String path, {
    String method = 'GET',
    Map<String, dynamic>? query,
  }) => executeApiCall(() async {
    final response = await _dio.request<Map<String, dynamic>>(
      path,
      options: Options(method: method),
      queryParameters: query,
    );
    final body = response.data;
    if (body == null) {
      throw FormatException(DalmL10n.current.postcardResponseEmpty);
    }
    final envelope = ApiResponseDto<Map<String, dynamic>>.fromJson(body, _map);
    final data = envelope.data;
    if (!envelope.isSuccess || data == null) {
      throw DioException.badResponse(
        statusCode: response.statusCode ?? 200,
        requestOptions: response.requestOptions,
        response: response,
      );
    }
    return data;
  });

  static Map<String, dynamic> _map(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw FormatException(DalmL10n.current.postcardResponseInvalidFormat);
    }
    return json;
  }

  static Postcard _postcard(Object? json) {
    final data = _map(json);
    return Postcard(
      id: data['id'] as String,
      matchId: data['match_id'] as String?,
      sender: _map(data['sender'])['nickname'] as String,
      receiver: _map(data['receiver'])['nickname'] as String,
      content: data['content'] as String,
      isRead: data['is_read'] as bool,
      sentAt: DateTime.parse(data['sent_at'] as String),
      thumbnailUrl: data['moment_thumbnail_url'] as String,
      sourceLanguage: data['source_language'] as String?,
      translatedContent: switch (data['translated_content']) {
        final String text when text.trim().isNotEmpty => text,
        _ => null,
      },
      translationStatus: PostcardTranslationStatus.parse(
        data['translation_status'],
      ),
    );
  }
}
