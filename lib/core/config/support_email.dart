import 'package:url_launcher/url_launcher.dart';

import 'app_config.dart';

/// 문의 메일을 쓰는 화면을 연다. 메일 앱이 없어 열지 못하면 false를 돌려준다.
Future<bool> openSupportEmail({required String subject, String? body}) async {
  // Uri의 queryParameters는 빈칸을 '+'로 바꿔 메일 제목에 '+'가 그대로 보인다.
  final query = [
    'subject=${Uri.encodeComponent(subject)}',
    if (body != null) 'body=${Uri.encodeComponent(body)}',
  ].join('&');
  final uri = Uri(scheme: 'mailto', path: AppConfig.supportEmail, query: query);

  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Object {
    return false;
  }
}
