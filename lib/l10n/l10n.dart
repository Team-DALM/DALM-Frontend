import 'package:flutter/widgets.dart';

import 'generated/app_localizations.dart';

export 'generated/app_localizations.dart';

/// 앱이 지원하는 언어. 첫 번째(한국어)가 문구의 원본이다.
const dalmSupportedLocales = [Locale('ko'), Locale('en'), Locale('ja')];

final AppLocalizations _korean = lookupAppLocalizations(const Locale('ko'));

/// 화면 밖(뷰 모델, 오류 문구, 날짜 표기)에서 쓰는 현재 언어의 문구.
///
/// [DalmApp]이 화면 언어가 정해질 때마다 [current]를 바꾼다.
/// 위젯 안에서는 `context.l10n`을 쓴다.
abstract final class DalmL10n {
  static AppLocalizations current = _korean;

  /// 기기 언어가 한국어·일본어면 그 언어로, 그 밖에는 영어로 보여 준다.
  static Locale resolve(Locale? device, Iterable<Locale> supported) =>
      resolveList(device == null ? null : [device], supported);

  /// 기기의 선호 언어를 차례로 보며 앱이 지원하는 첫 언어를 고른다.
  /// 예: 프랑스어 → 일본어 순이면 일본어. 하나도 없으면 영어.
  static Locale resolveList(
    List<Locale>? preferred,
    Iterable<Locale> supported,
  ) {
    for (final device in preferred ?? const <Locale>[]) {
      for (final locale in supported) {
        if (locale.languageCode == device.languageCode) return locale;
      }
    }
    return const Locale('en');
  }
}

extension DalmL10nContext on BuildContext {
  /// 이 화면 언어의 문구. 언어 설정이 없는 곳(일부 테스트, 미리보기)에서는
  /// 한국어로 돌아간다.
  AppLocalizations get l10n => AppLocalizations.of(this) ?? _korean;
}
