import 'package:dalm/core/network/dio_provider.dart';
import 'package:dalm/features/safety/presentation/views/blocked_users_screen.dart';
import 'package:dalm/features/safety/presentation/views/hidden_items_screen.dart';
import 'package:dalm/features/safety/presentation/views/report_history_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_safety_server.dart';

void main() {
  Future<FakeSafetyServer> pump(
    WidgetTester tester,
    Widget screen,
    FakeReply Function(RequestOptions request) reply, {
    TextScaler textScaler = TextScaler.noScaling,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 780);
    addTearDown(tester.view.reset);
    final server = FakeSafetyServer(reply);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [dioProvider.overrideWithValue(server.dio)],
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: textScaler),
            child: child!,
          ),
          home: screen,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return server;
  }

  FakeReply hiddenLists(RequestOptions request) => switch (request.path) {
    'moments' => page([hiddenMomentJson('match-1', title: '노을 진 다리')]),
    'postcards/received' => page([
      postcardJson(
        'postcard-1',
        sentAt: '2026-11-20T06:00:00Z',
        content: '창가의 엽서',
      ),
    ]),
    _ => page([]),
  };

  testWidgets('숨긴 순간을 다시 표시하면 목록과 개수에서 빠진다', (tester) async {
    final server = await pump(
      tester,
      const HiddenItemsScreen(),
      (request) => request.method == 'PATCH'
          ? ok({'match_id': 'match-1', 'hidden': false})
          : hiddenLists(request),
    );
    expect(find.text('노을 진 다리'), findsOneWidget);
    expect(find.text('숨긴 순간 1'), findsOneWidget);

    await tester.tap(find.text('다시 표시'));
    await tester.pumpAndSettle();

    expect(server.log, contains('PATCH matches/match-1/visibility'));
    expect(find.text('노을 진 다리'), findsNothing);
    expect(find.text('숨긴 순간 0'), findsOneWidget);
    expect(find.text('숨긴 순간이 없어요.'), findsOneWidget);
  });

  testWidgets('숨긴 엽서를 다시 표시하지 못하면 남겨 두고 까닭을 알린다', (tester) async {
    await pump(
      tester,
      const HiddenItemsScreen(),
      (request) => request.method == 'PATCH'
          ? failure(500, '잠시 후 다시 시도해주세요.')
          : hiddenLists(request),
    );
    await tester.tap(find.text('숨긴 엽서 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('다시 표시'));
    await tester.pumpAndSettle();

    expect(find.text('창가의 엽서'), findsOneWidget);
    expect(find.text('잠시 후 다시 시도해주세요.'), findsOneWidget);
    // 버튼이 다시 살아나 한 번 더 누를 수 있다.
    expect(
      tester.widget<OutlinedButton>(find.byType(OutlinedButton)).enabled,
      isTrue,
    );
  });

  testWidgets('숨긴 항목 응답이 이상해도 개발용 오류 내용을 보여 주지 않는다', (tester) async {
    var broken = true;
    await pump(
      tester,
      const HiddenItemsScreen(),
      (request) => broken
          ? page([
              {'id': 1},
            ])
          : hiddenLists(request),
    );
    expect(find.text('숨긴 항목을 처리하지 못했어요. 다시 시도해주세요.'), findsOneWidget);
    expect(find.textContaining('Exception'), findsNothing);
    expect(find.textContaining('type '), findsNothing);

    broken = false;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(find.text('노을 진 다리'), findsOneWidget);
  });

  testWidgets('차단을 풀지 못하면 목록에 남기고 까닭을 알린 뒤, 다시 풀 수 있다', (tester) async {
    var fail = true;
    await pump(tester, const BlockedUsersScreen(), (request) {
      if (request.method == 'GET') {
        return page([blockedUserJson('user-1', '조용한 여행자')]);
      }
      return fail ? failure(403, '권한 없음') : noContent;
    });
    await tester.tap(find.text('차단 해제'));
    await tester.pumpAndSettle();
    expect(find.text('조용한 여행자'), findsOneWidget);
    expect(find.text('해당 요청을 처리할 권한이 없습니다.'), findsOneWidget);

    fail = false;
    await tester.tap(find.text('차단 해제'));
    await tester.pumpAndSettle();
    expect(find.text('조용한 여행자'), findsNothing);
    expect(find.text('차단한 사용자가 없어요.'), findsOneWidget);
  });

  testWidgets('신고 내역을 불러오지 못하면 다시 시도할 수 있다', (tester) async {
    var fail = true;
    await pump(
      tester,
      const ReportHistoryScreen(),
      (_) =>
          fail ? failure(503, '점검 중이에요.') : page([reportJson('3fa85f64-5717')]),
    );
    expect(find.text('점검 중이에요.'), findsOneWidget);

    fail = false;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(find.textContaining('3FA85F64'), findsOneWidget);
  });

  testWidgets('글자를 두 배로 키워도 숨긴 항목 화면이 넘치지 않는다', (tester) async {
    await pump(
      tester,
      const HiddenItemsScreen(),
      hiddenLists,
      textScaler: const TextScaler.linear(2),
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('숨긴 엽서 1'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('창가의 엽서'), findsOneWidget);
  });
}
