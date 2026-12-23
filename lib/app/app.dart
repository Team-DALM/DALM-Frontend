import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_language.dart';
import '../l10n/l10n.dart';
import 'language_change_sync.dart';
import 'phone_portrait_lock.dart';
import 'router/app_router.dart';
import 'session_end_sync.dart';
import 'theme/dalm_theme.dart';

class DalmApp extends ConsumerWidget {
  const DalmApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final language = ref.watch(appLanguageProvider);

    return MaterialApp.router(
      title: 'DALM',
      debugShowCheckedModeBanner: false,
      theme: DalmTheme.light,
      routerConfig: router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: dalmSupportedLocales,
      // 나 탭에서 언어를 골랐으면 그 언어로, 아니면(null) 기기 언어를 따른다.
      locale: language.locale,
      localeListResolutionCallback: DalmL10n.resolveList,
      builder: (context, child) {
        // 화면 밖에서 만드는 문구(오류, 날짜)도 같은 언어를 쓰게 한다.
        DalmL10n.current = context.l10n;
        return LanguageChangeSync(
          child: SessionEndSync(
            child: PhonePortraitLock(child: child ?? const SizedBox.shrink()),
          ),
        );
      },
    );
  }
}
