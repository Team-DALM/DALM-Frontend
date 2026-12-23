import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/l10n/generated/app_localizations.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

    await tester.tap(find.byIcon(CupertinoIcons.chevron_back));
    await tester.pumpAndSettle();

    expect(find.text('home'), findsOneWidget);
    expect(router.canPop(), isFalse);
  });

  testWidgets('바로 연 화면이라 뒤로 갈 곳이 없으면 홈으로 간다', (tester) async {
    await pumpApp(tester);
    router.go('/detail');
    await tester.pumpAndSettle();
    expect(router.canPop(), isFalse);

    await tester.tap(find.byIcon(CupertinoIcons.chevron_back));
    await tester.pumpAndSettle();

    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('맨 위에서는 아래 선이 없고, 내용이 밑으로 지나갈 때만 선과 바탕이 생긴다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          extendBodyBehindAppBar: true,
          appBar: const DalmAppBar(
            title: '약관',
            backgroundColor: Colors.transparent,
          ),
          body: ListView(children: const [SizedBox(height: 3000)]),
        ),
      ),
    );
    AppBar bar() => tester.widget<AppBar>(find.byType(AppBar));
    expect(bar().shape, isNull);
    expect(bar().backgroundColor, Colors.transparent);

    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(bar().shape, isNotNull);
    expect(bar().backgroundColor, isNot(Colors.transparent));

    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(bar().shape, isNull);
    expect(bar().backgroundColor, Colors.transparent);
  });

  testWidgets('제목은 왼쪽에만 버튼이 있어도 화면 가운데에 놓인다', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          appBar: DalmAppBar(title: '알림 설정', showBackButton: true),
        ),
      ),
    );
    expect(
      tester.getCenter(find.text('알림 설정')).dx,
      closeTo(tester.getSize(find.byType(Scaffold)).width / 2, .5),
    );
  });

  testWidgets('밝은 바탕에서는 투명해도 상태 표시줄 글씨가 어둡다', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          extendBodyBehindAppBar: true,
          appBar: DalmAppBar(
            title: '오늘의 사진',
            backgroundColor: Colors.transparent,
          ),
        ),
      ),
    );
    final style = tester
        .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
          find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
        )
        .value;
    expect(style.statusBarIconBrightness, Brightness.dark);
    expect(style.statusBarBrightness, Brightness.light);
    expect(style.systemNavigationBarColor, isNull);
  });

  testWidgets('제목 아래에 고정된 줄이 있는 화면은 올려도 제목 아래 선을 긋지 않는다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: const DalmAppBar(title: '알림', showLineWhenScrolled: false),
          body: ListView(children: const [SizedBox(height: 3000)]),
        ),
      ),
    );
    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(tester.widget<AppBar>(find.byType(AppBar)).shape, isNull);
  });
}
