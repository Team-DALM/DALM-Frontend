import 'package:dalm/l10n/l10n.dart';

/// 서버 언어 코드(`ko`·`en`·`ja`)를 화면 언어로 된 이름으로. 모르는 값은 null.
String? postcardLanguageName(AppLocalizations l10n, String? code) =>
    switch (code) {
      'ko' => l10n.postcardLanguageKo,
      'en' => l10n.postcardLanguageEn,
      'ja' => l10n.postcardLanguageJa,
      _ => null,
    };
