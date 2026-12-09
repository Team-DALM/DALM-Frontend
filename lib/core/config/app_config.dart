import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract final class AppConfig {
  static const isProduction =
      kReleaseMode && !bool.fromEnvironment('DALM_DEVELOPMENT_BUILD');

  static void validateForStartup() {
    if (!isProduction) return;
    apiBaseUrl;
    if (useFakePhotoAnalysis) {
      throw StateError('배포 빌드에서는 모의 사진 분석을 사용할 수 없습니다.');
    }
  }

  static const supportEmail = 'imkara123@gmail.com'; //관리자 이메일

  static String get kakaoNativeAppKey {
    final value = dotenv.env['KAKAO_NATIVE_APP_KEY']?.trim();

    if (value == null || value.isEmpty) {
      throw StateError('KAKAO_NATIVE_APP_KEY가 설정되지 않았습니다.');
    }

    return value;
  }

  static String get apiBaseUrl {
    final value = dotenv.env['API_BASE_URL']?.trim();

    if (value == null || value.isEmpty) {
      throw StateError('API_BASE_URL이 설정되지 않았습니다.');
    }

    final uri = Uri.tryParse(value);

    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      throw StateError('API_BASE_URL 형식이 올바르지 않습니다: $value');
    }

    if (isProduction && uri.scheme != 'https') {
      throw StateError('배포 빌드의 API 주소는 HTTPS여야 합니다.');
    }

    return value.endsWith('/') ? value : '$value/';
  }

  static bool get useFakePhotoAnalysis {
    return dotenv.env['USE_FAKE_PHOTO_ANALYSIS']?.toLowerCase() == 'true';
  }

  static String get fakePhotoAnalysisResult {
    return dotenv.env['FAKE_PHOTO_ANALYSIS_RESULT']?.toUpperCase() ??
        'SEARCHING';
  }

  static final termsOfServiceUri = Uri.parse(
    'https://app.notion.com/p/DALM-3d4cb76aa8eb80ab821be73c75ceb66f'
    '?source=copy_link',
  );

  static final privacyPolicyUri = Uri.parse(
    'https://app.notion.com/p/DALM-3d4cb76aa8eb800f990fc47505de6767'
    '?source=copy_link',
  );
}
