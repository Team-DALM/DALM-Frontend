import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:kakao_flutter_sdk_user/kakao_flutter_sdk_user.dart';

import '../../firebase_options.dart';
import '../../l10n/app_language.dart';
import '../../l10n/l10n.dart';
import '../config/app_config.dart';
import 'app_error_reporter.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

Future<void> bootstrap({required Widget app}) async {
  WidgetsFlutterBinding.ensureInitialized();
  installAppErrorHandlers();

  try {
    await dotenv.load(fileName: '.env');
    AppConfig.validateForStartup();
  } on Object catch (error, stackTrace) {
    reportAppError(error, stackTrace, context: '앱 설정 불러오기 실패');
    runApp(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: dalmSupportedLocales,
        localeResolutionCallback: DalmL10n.resolve,
        home: Scaffold(
          body: Center(
            child: Builder(
              builder: (context) => Text(context.l10n.coreBootstrapFailed),
            ),
          ),
        ),
      ),
    );
    return;
  }
  // 첫 화면부터 나 탭에서 고른 언어로 그린다. 읽지 못하면 기기 언어를 따른다.
  await runStartupStep('앱 언어 불러오기', AppLanguagePreferences.load);
  // 실패하면 카카오 로그인만 실패 안내로 끝난다.
  await runStartupStep(
    '카카오 SDK 시작',
    () => KakaoSdk.init(nativeAppKey: AppConfig.kakaoNativeAppKey),
  );
  // 실패하면 이번 실행 동안 푸시 알림만 받지 못한다.
  await runStartupStep('Firebase 시작', () async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  });

  runApp(app);
}

/// 앱을 띄우기 전 준비 하나를 실행한다.
///
/// 여기서 멈추면 기기 시작 화면에 갇히므로, 실패하거나 [timeout]보다 오래
/// 걸려도 기록만 남기고 앱은 띄운다.
Future<void> runStartupStep(
  String name,
  Future<void> Function() step, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  try {
    await step().timeout(timeout);
  } on Object catch (error, stackTrace) {
    reportAppError(error, stackTrace, context: '$name 실패');
  }
}
