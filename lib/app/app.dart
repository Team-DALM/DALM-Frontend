import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import 'router/app_router.dart';
import 'theme/dalm_theme.dart';

class DalmApp extends ConsumerWidget {
  const DalmApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'DALM',
      debugShowCheckedModeBanner: false,
      theme: DalmTheme.light,
      routerConfig: router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: dalmSupportedLocales,
      localeListResolutionCallback: DalmL10n.resolveList,
      builder: (context, child) {
        // 화면 밖에서 만드는 문구(오류, 날짜)도 같은 언어를 쓰게 한다.
        DalmL10n.current = context.l10n;
        return child ?? const SizedBox.shrink();
      },
    );
  }
}
