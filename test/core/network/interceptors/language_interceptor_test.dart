import 'package:dalm/core/network/interceptors/language_interceptor.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<String?> _acceptLanguage(LanguageInterceptor interceptor) async {
  final dio = Dio()
    ..interceptors.add(interceptor)
    ..interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) => handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: options.headers['Accept-Language'],
          ),
        ),
      ),
    );
  final response = await dio.get<String>('https://example.com');
  return response.data;
}

void main() {
  test('한국어면 한국어만 보낸다', () async {
    expect(await _acceptLanguage(LanguageInterceptor()), 'ko');
  });

  test('다른 언어면 그 언어를 먼저, 한국어를 낮은 순위로 보낸다', () async {
    expect(
      await _acceptLanguage(LanguageInterceptor(languageCode: () => 'en')),
      'en, ko;q=0.5',
    );
  });

  test('요청 때마다 지금 화면 언어를 읽는다', () async {
    final interceptor = LanguageInterceptor();
    DalmL10n.current = lookupAppLocalizations(const Locale('ja'));
    expect(await _acceptLanguage(interceptor), 'ja, ko;q=0.5');
  });
}
