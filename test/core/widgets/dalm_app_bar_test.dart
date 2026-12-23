import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  late GoRouter router;

  Widget detail(String name) => Scaffold(
    appBar: DalmAppBar(title: name, showBackButton: true),
    body: Text(name),
  );

  setUp(() {
    router = GoRouter(
      initialLocation: AppRoutes.home,
      routes: [
        GoRoute(
          path: AppRoutes.home,
          builder: (_, _) => const Scaffold(body: Text('home')),
        ),
        GoRoute(path: '/detail', builder: (_, _) => detail('detail')),
      ],
    );
  });

  tearDown(() => router.dispose());

  Future<void> pumpApp(WidgetTester tester) => tester.pumpWidget(
    MaterialApp.router(
      routerConfig: router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );

  testWidgets('뒤로 갈 화면이 있으면 이전 화면으로 돌아간다', (tester) async {
    await pumpApp(tester);
    router.push('/detail');
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();

    expect(find.text('home'), findsOneWidget);
    expect(router.canPop(), isFalse);
  });

  testWidgets('바로 연 화면이라 뒤로 갈 곳이 없으면 홈으로 간다', (tester) async {
    await pumpApp(tester);
    router.go('/detail');
    await tester.pumpAndSettle();
    expect(router.canPop(), isFalse);

    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();

    expect(find.text('home'), findsOneWidget);
  });
}
