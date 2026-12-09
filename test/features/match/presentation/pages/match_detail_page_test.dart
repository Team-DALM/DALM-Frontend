import 'package:dalm/core/widgets/dalm_button.dart';
import 'package:dalm/core/widgets/dalm_photo_pair.dart';
import 'package:dalm/features/match/data/providers/match_data_providers.dart';
import 'package:dalm/features/match/domain/entities/match_detail.dart';
import 'package:dalm/features/match/domain/repositories/match_repository.dart';
import 'package:dalm/features/match/presentation/pages/match_detail_page.dart';
import 'package:dalm/features/match/presentation/routes/match_routes.dart';
import 'package:dalm/features/match/presentation/widgets/match_postcard_action.dart';
import 'package:dalm/features/moment/domain/entities/moment_status.dart';
import 'package:dalm/features/moment/domain/entities/moment_summary.dart';
import 'package:dalm/features/moment/presentation/routes/moment_routes.dart';
import 'package:dalm/features/moment/presentation/view_models/moment_detail_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  const cases = {
    PostcardPermission.canSend: '익명 엽서 보내기',
    PostcardPermission.waitingForFirst: '상대의 첫 엽서를 기다리고 있어요',
    PostcardPermission.waitingForReply: '상대의 답장을 기다리고 있어요',
    PostcardPermission.blocked: '지금은 엽서를 보낼 수 없어요',
  };
  for (final entry in cases.entries) {
    testWidgets('${entry.value}: 서버 발송 권한에 맞는 행동만 노출한다', (tester) async {
      var written = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MatchPostcardAction(
              permission: entry.key,
              onWrite: () => written = true,
            ),
          ),
        ),
      );
      expect(find.text(entry.value), findsOneWidget);
      if (entry.key == PostcardPermission.canSend) {
        expect(find.byType(DalmButton), findsOneWidget);
        expect(find.textContaining('먼저'), findsNothing);
        await tester.tap(find.text(entry.value));
        expect(written, isTrue);
      } else {
        expect(find.byType(DalmButton), findsNothing);
        expect(written, isFalse);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('작은 화면에서 설명을 표시하고 가짜 점수와 촬영 정보를 표시하지 않는다', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 600);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [matchRepositoryProvider.overrideWithValue(_Repository())],
        child: MaterialApp(
          home: MatchDetailPage(
            matchId: 'match-1',
            onSearchingDetail: (_) {},
            onPostcardWrite: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('MATCHED · AUG 06'), findsOneWidget);
    expect(find.byType(DalmPhotoPair), findsOneWidget);
    final send = find.text('익명 엽서 보내기');
    expect(send.hitTestable(), findsOneWidget);
    final buttonPosition = tester.getTopLeft(send);
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -250),
    );
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(send), buttonPosition);
    expect(find.text(_explanation), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.textContaining('APART'), findsNothing);
    expect(find.textContaining('18:42'), findsNothing);
    expect(find.text('도착한 엽서 읽기'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('홈 매칭 공개 경로에서 열람 기록 후 매칭 상세를 연다', (tester) async {
    final router = GoRouter(
      initialLocation: MatchRouteLocations.reveal('match-1'),
      routes: matchRootRoutes,
    );
    addTearDown(router.dispose);
    final viewed = <String>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          matchRepositoryProvider.overrideWithValue(_Repository()),
          markMatchViewedProvider.overrideWithValue(
            (id) async => viewed.add(id),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('하루에 닮은 순간을 찾았어요.'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('두 장면이 닮은 이유 보기'), 150);
    await tester.tap(find.text('두 장면이 닮은 이유 보기'));
    await tester.pumpAndSettle();
    expect(viewed, ['match-1']);
    expect(find.byType(MatchDetailPage), findsOneWidget);
  });

  testWidgets('보내기는 엽서 작성 경로를 연다', (tester) async {
    final router = _router();
    addTearDown(router.dispose);
    await _pumpRouter(tester, router);
    await tester.scrollUntilVisible(find.text('익명 엽서 보내기'), 150);
    await tester.tap(find.text('익명 엽서 보내기'));
    await tester.pumpAndSettle();
    expect(find.text('익명 엽서 쓰기'), findsOneWidget);
  });

  testWidgets('탐색 상세는 매칭된 사진의 상태를 표시한다', (tester) async {
    final router = _router();
    addTearDown(router.dispose);
    await _pumpRouter(tester, router);
    await tester.tap(find.text('탐색 상세'));
    await tester.pumpAndSettle();
    expect(find.text('MATCHED'), findsOneWidget);
    expect(find.text('EXPIRED · 7 DAYS'), findsNothing);
  });

  testWidgets('조회 실패 후 재시도한다', (tester) async {
    final repository = _Repository()..fail = true;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [matchRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(
          home: MatchDetailPage(
            matchId: 'match-1',
            onSearchingDetail: (_) {},
            onPostcardWrite: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('닮은 순간을 불러오지 못했어요.'), findsOneWidget);
    repository.fail = false;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(find.byType(DalmPhotoPair), findsOneWidget);
    expect(repository.calls, ['match-1', 'match-1']);
  });
}

GoRouter _router() => GoRouter(
  initialLocation: '/matches/match-1',
  routes: [...matchRootRoutes, ...momentRootRoutes],
);

Future<void> _pumpRouter(WidgetTester tester, GoRouter router) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        matchRepositoryProvider.overrideWithValue(_Repository()),
        momentDetailViewModelProvider('photo-1').overrideWith(
          (ref) async => MomentSummary(
            photoId: 'photo-1',
            imageUrl: 'https://example.com/photo.jpg',
            status: MomentStatus.matched,
            registeredAt: DateTime(2026, 8, 6),
            aiTitle: '같은 방향을 바라본 두 장면',
            matchId: 'match-1',
            matchedAt: DateTime(2026, 8, 6),
          ),
        ),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

const _explanation = '창 너머 풍경과 손에 쥔 작은 물건이 닮았어요.';

final class _Repository implements MatchRepository {
  final calls = <String>[];
  bool fail = false;

  @override
  Future<MatchDetail> getMatchDetail(String matchId) async {
    calls.add(matchId);
    if (fail) throw Exception('조회 실패');
    return MatchDetail.preview(
      id: matchId,
      myPhotoId: 'photo-1',
      myImageUrl: 'https://example.com/photo.jpg',
      partnerImageUrl: 'https://example.com/partner.jpg',
      explanation: _explanation,
      matchedAt: DateTime(2026, 8, 6),
      postcardPermission: PostcardPermission.canSend,
    );
  }
}
