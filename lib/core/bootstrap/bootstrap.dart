import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:kakao_flutter_sdk_user/kakao_flutter_sdk_user.dart';

import '../../firebase_options.dart';
import '../../l10n/app_language.dart';
import '../../l10n/l10n.dart';
import '../config/app_config.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

Future<void> bootstrap({required Widget app}) async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: '.env');
    AppConfig.validateForStartup();
  } on Object {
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
  // 첫 화면부터 나 탭에서 고른 언어로 그린다.
  await AppLanguagePreferences.load();
  await KakaoSdk.init(nativeAppKey: AppConfig.kakaoNativeAppKey);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  runApp(app);
}
