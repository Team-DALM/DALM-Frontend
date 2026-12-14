import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 사용자가 나 탭에서 고르는 앱 언어. [system]이면 기기 언어를 따른다.
enum AppLanguage {
  system(null),
  ko('ko'),
  en('en'),
  ja('ja');

  const AppLanguage(this.code);

  /// 저장할 때 쓰는 언어 코드. [system]은 저장하지 않는다.
  final String? code;

  /// [MaterialApp.locale]에 넣을 값. `null`이면 기기 언어를 따른다.
  Locale? get locale => code == null ? null : Locale(code!);

  /// 그 언어로 쓴 언어 이름. 어떤 화면 언어에서도 자기 이름으로 보여 준다.
  String? get nativeName => switch (this) {
    system => null,
    ko => '한국어',
    en => 'English',
    ja => '日本語',
  };

  static AppLanguage fromCode(String? code) => AppLanguage.values.firstWhere(
    (language) => language.code != null && language.code == code,
    orElse: () => system,
  );
}

/// 고른 앱 언어를 기기에 저장한다.
abstract final class AppLanguagePreferences {
  static const key = 'dalm_app_language';

  /// 앱을 띄우기 전에 [load]로 읽어 둔 값. 첫 화면부터 고른 언어로 그리려고
  /// 저장소를 비동기로 읽는 대신 이 값으로 시작한다.
  static AppLanguage initial = AppLanguage.system;

  static Future<void> load() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      initial = AppLanguage.fromCode(preferences.getString(key));
    } on Object {
      // 읽지 못하면 기기 언어를 따른다.
      initial = AppLanguage.system;
    }
  }

  static Future<void> save(AppLanguage language) async {
    final preferences = await SharedPreferences.getInstance();
    final code = language.code;
    if (code == null) {
      await preferences.remove(key);
    } else {
      await preferences.setString(key, code);
    }
  }
}

final appLanguageProvider = NotifierProvider<AppLanguageNotifier, AppLanguage>(
  AppLanguageNotifier.new,
);

class AppLanguageNotifier extends Notifier<AppLanguage> {
  @override
  AppLanguage build() => AppLanguagePreferences.initial;

  /// 화면 언어를 바로 바꾸고 기기에 저장한다.
  Future<void> select(AppLanguage language) async {
    state = language;
    AppLanguagePreferences.initial = language;
    await AppLanguagePreferences.save(language);
  }
}
