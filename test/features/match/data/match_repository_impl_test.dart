import 'dart:convert';
import 'dart:typed_data';

import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/features/match/data/datasources/match_remote_data_source.dart';
import 'package:dalm/features/match/data/dtos/match_detail_dto.dart';
import 'package:dalm/features/match/data/mappers/match_mapper.dart';
import 'package:dalm/features/match/data/repositories/match_repository_impl.dart';
import 'package:dalm/features/match/domain/entities/match_detail.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Swagger 형식의 응답에서 사진·설명·발송 권한을 읽는다', () async {
    final adapter = _Adapter({'data': _detail(), 'error': null});
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/v1/'))
      ..httpClientAdapter = adapter;
    addTearDown(dio.close);
    final repository = MatchRepositoryImpl(DioMatchRemoteDataSource(dio));
    final result = await repository.getMatchDetail('match-1');
    expect(adapter.request?.uri.path, '/v1/matches/match-1');
    expect(result.id, 'match-1');
    expect(result.myPhotoId, 'photo-1');
    expect(result.partnerImageUrl, 'https://example.com/partner.jpg');
    expect(result.explanation, '두 사진의 구도와 빛이 닮았어요.');
    expect(result.similarityScores, {'composition': 0.92, 'mood': 1.0});
    expect(result.matchedAt, DateTime.utc(2026, 8, 6));
    expect(result.postcardPermission, PostcardPermission.canSend);
  });

  test('서버 권한 네 가지를 변환한다', () {
    const cases = {
      'CAN_SEND': PostcardPermission.canSend,
      'WAITING_FOR_FIRST': PostcardPermission.waitingForFirst,
      'WAITING_FOR_REPLY': PostcardPermission.waitingForReply,
      'BLOCKED': PostcardPermission.blocked,
    };
    for (final entry in cases.entries) {
      final dto = MatchDetailDto.fromJson(_detail(permission: entry.key));
      expect(MatchMapper.toDetailEntity(dto).postcardPermission, entry.value);
    }
  });

  test('선택한 매칭 평가를 서버 enum으로 저장한다', () async {
    final adapter = _Adapter({
      'data': {'match_id': 'match-1', 'rating': 'LIKE'},
      'error': null,
    });
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/v1/'))
      ..httpClientAdapter = adapter;
    addTearDown(dio.close);

    await DioMatchRemoteDataSource(dio).setMatchRating('match-1', 'LIKE');

    expect(adapter.request?.method, 'PUT');
    expect(adapter.request?.uri.path, '/v1/matches/match-1/rating');
    expect(adapter.request?.data, {'rating': 'LIKE'});
  });

  test('알 수 없는 권한은 전송 가능으로 추정하지 않는다', () {
    final dto = MatchDetailDto.fromJson(_detail(permission: 'UNKNOWN'));
    expect(() => MatchMapper.toDetailEntity(dto), throwsFormatException);
  });

  test('인증 실패를 공통 네트워크 오류로 전달한다', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/v1/'))
      ..httpClientAdapter = _Adapter({
        'error': {'code': 'UNAUTHORIZED', 'message': '로그인이 필요합니다.'},
      }, status: 401);
    addTearDown(dio.close);
    await expectLater(
      DioMatchRemoteDataSource(dio).getMatchDetail('match-1'),
      throwsA(
        isA<NetworkException>().having((e) => e.statusCode, 'status', 401),
      ),
    );
  });

  test('성공 상태 코드에 오류 응답이 오면 상세로 표시하지 않는다', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/v1/'))
      ..httpClientAdapter = _Adapter({
        'data': null,
        'error': {'code': 'NOT_FOUND', 'message': '매칭을 찾을 수 없습니다.'},
      });
    addTearDown(dio.close);
    await expectLater(
      DioMatchRemoteDataSource(dio).getMatchDetail('match-1'),
      throwsA(isA<NetworkException>()),
    );
  });
}

Map<String, dynamic> _detail({String permission = 'CAN_SEND'}) => {
  'id': 'match-1',
  'my_photo': {
    'id': 'photo-1',
    'image_url': 'https://example.com/photo.jpg',
    'registered_at': '2026-08-03T00:00:00Z',
    'deleted': false,
  },
  'partner_photo': {
    'id': 'photo-2',
    'image_url': 'https://example.com/partner.jpg',
    'registered_at': '2026-08-06T00:00:00Z',
    'deleted': false,
  },
  'partner': null,
  'explanation': '두 사진의 구도와 빛이 닮았어요.',
  'matched_at': '2026-08-06T00:00:00Z',
  'similarity_scores': {'composition': 0.92, 'mood': 1, 'color': null},
  'hidden': false,
  'postcard_permission': permission,
};

final class _Adapter implements HttpClientAdapter {
  _Adapter(this.body, {this.status = 200});
  final Map<String, dynamic> body;
  final int status;
  RequestOptions? request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
