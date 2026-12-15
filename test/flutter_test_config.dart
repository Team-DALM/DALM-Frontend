import 'dart:async';

import 'package:dalm/l10n/app_language.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// 테스트는 한국어 문구를 기준으로 쓴다.
///
/// 테스트 기기 언어는 기본이 en_US라, 앱 전체를 띄우는 테스트가 영어로
/// 바뀌지 않게 테스트마다 기기 언어를 한국어로 맞추고, 화면 밖 문구
/// ([DalmL10n.current])도 한국어로 되돌린다. 다른 언어는 테스트 안에서
/// 따로 바꿔서 본다.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    binding.platformDispatcher.localeTestValue = const Locale('ko');
    binding.platformDispatcher.localesTestValue = const [Locale('ko')];
    DalmL10n.current = lookupAppLocalizations(const Locale('ko'));
  });
  tearDown(() {
    binding.platformDispatcher.clearLocaleTestValue();
    binding.platformDispatcher.clearLocalesTestValue();
    DalmL10n.current = lookupAppLocalizations(const Locale('ko'));
    // 언어 설정을 바꾼 테스트가 다음 테스트로 새지 않게 기기 언어로 되돌린다.
    AppLanguagePreferences.initial = AppLanguage.system;
  });
  await testMain();
}
