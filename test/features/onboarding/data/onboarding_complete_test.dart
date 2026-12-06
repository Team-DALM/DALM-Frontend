import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/features/onboarding/data/datasources/onboarding_remote_data_source.dart';
import 'package:dalm/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('온보딩 완료 시 랜덤 닉네임과 필수 동의값을 multipart로 전달한다', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/v1/'));

    dio.httpClientAdapter = _FakeHttpClientAdapter((options) async {
      expect(options.method, 'POST');
      expect(options.uri.path, '/v1/users/onboarding');

      final formData = options.data as FormData;
      final fields = Map<String, String>.fromEntries(formData.fields);

      expect(OnboardingRepositoryImpl.nicknames, contains(fields['nickname']));
      expect(fields['service_terms_agreed'], 'true');
      expect(fields['privacy_policy_agreed'], 'true');
      expect(fields['age_14_confirmed'], 'true');
      expect(fields['marketing_agreed'], 'false');
      expect(fields['service_terms_version'], '1.0');
      expect(fields['privacy_policy_version'], '1.0');

      return _jsonResponse(201, {
        'data': {
          'id': 'user-id',
          'nickname': fields['nickname'],
          'profile_image_url': null,
          'bio': null,
          'status': 'ACTIVE',
          'stats': {},
          'created_at': '2026-10-10T00:00:00Z',
        },
        'error': null,
      });
    });

    final repository = OnboardingRepositoryImpl(
      DioOnboardingRemoteDataSource(dio),
      random: Random(0),
    );

    await repository.complete();
    dio.close(force: true);
  });

  test('576개 조합은 모두 다르고 API의 길이 제한을 충족한다', () {
    final names = OnboardingRepositoryImpl.nicknames;
    expect(names.toSet(), hasLength(576));
    expect(
      names.every((name) => name.length >= 2 && name.length <= 12),
      isTrue,
    );
    expect(names, containsAll(['노을빛우체통', '비갠골목산책자', '밤하늘수집가']));
  });

  for (final (conflicts, code, expectedRequests) in [
    (2, 'NICKNAME_CONFLICT', 3),
    (100, 'NICKNAME_CONFLICT', 12),
    (100, 'OTHER_CONFLICT', 1),
  ]) {
    test('온보딩 오류 $code ($conflicts회)에서 요청을 $expectedRequests회 보낸다', () async {
      final names = <String>{};
      final dio = Dio(BaseOptions(baseUrl: 'https://example.com/v1/'));
      addTearDown(dio.close);
      dio.httpClientAdapter = _FakeHttpClientAdapter((options) {
        final fields = Map<String, String>.fromEntries(
          (options.data as FormData).fields,
        );
        expect(names.add(fields['nickname']!), isTrue);
        if (names.length <= conflicts) {
          return _jsonResponse(409, {
            'error': {'code': code, 'message': '충돌'},
          });
        }
        return _jsonResponse(201, {'data': null, 'error': null});
      });
      final repository = OnboardingRepositoryImpl(
        DioOnboardingRemoteDataSource(dio),
        random: Random(0),
      );

      if (conflicts < expectedRequests) {
        await repository.complete();
      } else {
        await expectLater(
          repository.complete(),
          throwsA(
            isA<NetworkException>().having((error) => error.code, 'code', code),
          ),
        );
      }
      expect(names, hasLength(expectedRequests));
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
