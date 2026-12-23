import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/features/onboarding/data/datasources/onboarding_remote_data_source.dart';
import 'package:dalm/features/onboarding/data/nickname_words.dart';
import 'package:dalm/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:dalm/features/onboarding/domain/entities/onboarding_consents.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

const _allAgreed = OnboardingConsents(
  age14Confirmed: true,
  serviceTermsAgreed: true,
  privacyPolicyAgreed: true,
);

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

    await repository.complete(_allAgreed);
    dio.close(force: true);
  });

  test('동의값은 늘 참으로 보내지 않고 사용자가 표시한 그대로 보낸다', () async {
    for (final (consents, expected) in [
      (
        const OnboardingConsents(
          age14Confirmed: false,
          serviceTermsAgreed: true,
          privacyPolicyAgreed: true,
        ),
        {'age': 'false', 'terms': 'true', 'privacy': 'true'},
      ),
      (
        const OnboardingConsents(
          age14Confirmed: true,
          serviceTermsAgreed: false,
          privacyPolicyAgreed: false,
        ),
        {'age': 'true', 'terms': 'false', 'privacy': 'false'},
      ),
    ]) {
      late Map<String, String> fields;
      final dio = Dio(BaseOptions(baseUrl: 'https://example.com/v1/'));
      addTearDown(dio.close);
      dio.httpClientAdapter = _FakeHttpClientAdapter((options) {
        fields = Map.fromEntries((options.data as FormData).fields);
        return _jsonResponse(201, {'data': null, 'error': null});
      });

      await OnboardingRepositoryImpl(
        DioOnboardingRemoteDataSource(dio),
        random: Random(0),
      ).complete(consents);

      expect({
        'age': fields['age_14_confirmed'],
        'terms': fields['service_terms_agreed'],
        'privacy': fields['privacy_policy_agreed'],
      }, expected);
    }
  });

  for (final (code, words, samples) in [
    ('ko', NicknameWords.korean, ['노을빛우체통', '비갠골목산책자', '밤하늘수집가']),
    ('en', NicknameWords.english, ['Dusk Walker', 'Moon Reader']),
    ('ja', NicknameWords.japanese, ['夕焼けの旅人', '月明かりの読者']),
  ]) {
    test('$code 닉네임 1,600개는 모두 다르고, 두 단어는 12자, 숫자를 붙여도 20자 안이다', () {
      final names = words.all;
      expect(names.toSet(), hasLength(1600));
      expect(names, containsAll(samples));
      for (final name in names) {
        expect(name.length, inInclusiveRange(2, 12));
        if (code != 'ko') {
          expect(RegExp('[가-힣]').hasMatch(name), isFalse, reason: name);
        }
      }
      // 서버가 20자까지 받으므로 모든 이름에 숫자를 붙일 수 있다.
      final numbered = names.map((name) => words.numbered(name, 99));
      expect(numbered.whereType<String>(), hasLength(1600));
      expect(
        numbered.whereType<String>().every(
          (name) => name.length <= NicknameWords.maxLength,
        ),
        isTrue,
      );
    });
  }

  test('모르는 언어는 영어 닉네임으로 만든다', () {
    expect(NicknameWords.of('de'), same(NicknameWords.english));
  });

  test('화면 언어로 닉네임을 만든다', () async {
    for (final (code, words) in [
      ('ja', NicknameWords.japanese),
      ('en', NicknameWords.english),
    ]) {
      final sent = <String>[];
      final dio = Dio(BaseOptions(baseUrl: 'https://example.com/v1/'));
      addTearDown(dio.close);
      dio.httpClientAdapter = _FakeHttpClientAdapter((options) {
        sent.add(
          Map<String, String>.fromEntries(
            (options.data as FormData).fields,
          )['nickname']!,
        );
        return _jsonResponse(201, {'data': null, 'error': null});
      });
      await OnboardingRepositoryImpl(
        DioOnboardingRemoteDataSource(dio),
        random: Random(1),
        languageCode: () => code,
      ).complete(_allAgreed);
      expect(words.all, contains(sent.single));
    }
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
        await repository.complete(_allAgreed);
      } else {
        await expectLater(
          repository.complete(_allAgreed),
          throwsA(
            isA<NetworkException>().having((error) => error.code, 'code', code),
          ),
        );
      }
      expect(names, hasLength(expectedRequests));
      // 앞 8번은 단어 두 개로만, 9번째부터는 끝에 두 자리 숫자를 붙인다.
      final sent = names.toList();
      for (var index = 0; index < sent.length; index++) {
        expect(
          RegExp(r'\d{2}$').hasMatch(sent[index]),
          index >= 8,
          reason: sent[index],
        );
      }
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
