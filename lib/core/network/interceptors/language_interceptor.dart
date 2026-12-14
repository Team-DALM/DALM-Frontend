import 'package:dio/dio.dart';

import '../../../l10n/l10n.dart';

/// 요청마다 지금 화면 언어를 `Accept-Language`로 보낸다.
///
/// 서버가 만드는 문구(AI 제목, 사진 거절 사유, 오류 메시지)를 서버가
/// 사용자 언어로 내려 줄 수 있게 한다. 한국어를 첫째로, 한국어가 아니면
/// 한국어를 낮은 순위로 덧붙여 서버가 그 언어를 모를 때 한국어로 돌아가게 한다.
final class LanguageInterceptor extends Interceptor {
  LanguageInterceptor({String Function()? languageCode})
    : _languageCode = languageCode ?? _currentLanguageCode;

  final String Function() _languageCode;

  static String _currentLanguageCode() => DalmL10n.current.localeName;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final code = _languageCode();
    options.headers['Accept-Language'] = code == 'ko'
        ? 'ko'
        : '$code, ko;q=0.5';
    handler.next(options);
  }
}
