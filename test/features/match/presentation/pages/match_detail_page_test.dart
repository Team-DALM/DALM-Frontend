import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/core/widgets/dalm_button.dart';
import 'package:dalm/features/match/data/providers/match_data_providers.dart';
import 'package:dalm/features/match/domain/entities/match_detail.dart';
import 'package:dalm/features/match/domain/repositories/match_repository.dart';
import 'package:dalm/features/match/presentation/pages/match_detail_page.dart';
import 'package:dalm/features/match/presentation/routes/match_routes.dart';
import 'package:dalm/features/match/presentation/widgets/match_joined_photos.dart';
import 'package:dalm/features/match/presentation/widgets/match_postcard_action.dart';
import 'package:dalm/features/match/presentation/widgets/match_rating_prompt.dart';
import 'package:dalm/features/match/presentation/widgets/match_similarity_radar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  const cases = {
    PostcardPermission.canSend: '엽서 쓰기',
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
        child: MaterialApp(home: _page()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('발견 · 8월 6일'), findsOneWidget);
    expect(find.byType(MatchJoinedPhotos), findsOneWidget);
    final send = find.text('엽서 쓰기');
    expect(send.hitTestable(), findsOneWidget);
    final buttonPosition = tester.getTopLeft(send);
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -250),
    );
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(send), buttonPosition);
    expect(find.text(_explanation), findsOneWidget);
    expect(find.byType(MatchSimilarityRadar), findsNothing);
    expect(find.textContaining('APART'), findsNothing);
    expect(find.textContaining('18:42'), findsNothing);
    expect(find.text('도착한 엽서 읽기'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('화면 진입 효과가 끝나도 다각형 애니메이션을 다시 시작하지 않는다', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          matchRepositoryProvider.overrideWithValue(
            _Repository(scores: const {'scene': .87}),
          ),
        ],
        child: MaterialApp(home: _page()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    final animation = find.descendant(
      of: find.byType(MatchSimilarityRadar),
      matching: find.byType(TweenAnimationBuilder<double>),
    );
    final initial = tester.state(animation);
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.state(animation), same(initial));
    await tester.pumpAndSettle();
    expect(tester.state(animation), same(initial));
  });

  testWidgets('점수가 일부만 와도 닮은 이유 다섯 가지를 모두 보여 준다', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          matchRepositoryProvider.overrideWithValue(
            _Repository(scores: const {'scene': .87, 'color': .09}),
          ),
        ],
        child: MaterialApp(home: _page()),
      ),
    );
    await tester.pumpAndSettle();
    for (final label in const ['장면', '사물', '구도', '색감', '분위기']) {
      expect(find.text(label), findsOneWidget);
    }
    final radar = tester.widget<MatchSimilarityRadar>(
      find.byType(MatchSimilarityRadar),
    );
    expect(radar.scores, hasLength(5));
    expect({for (final score in radar.scores) score.color}, hasLength(5));
    expect(
      find.bySemanticsLabel('닮은 정도: 장면 87%, 사물 –, 구도 –, 색감 9%, 분위기 –'),
      findsOneWidget,
    );
    expect(find.text('87%'), findsOneWidget);
    expect(find.text('9%'), findsOneWidget);
    expect(find.text('–'), findsNWidgets(3));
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
          // 실제처럼 확인한 매칭으로도 남긴다. 그래야 상세가 다시 보내지 않는다.
          markMatchViewedProvider.overrideWith(
            (ref) => (id) async {
              viewed.add(id);
              ref.read(viewedMatchesProvider.notifier).markViewed(id);
            },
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
    await tester.scrollUntilVisible(find.text('엽서 쓰기'), 150);
    await tester.tap(find.text('엽서 쓰기'));
    await tester.pumpAndSettle();
    expect(find.text('엽서 쓰기'), findsOneWidget);
  });

  testWidgets('매칭 상세에는 탐색 상세 버튼이 없다', (tester) async {
    final router = _router();
    addTearDown(router.dispose);
    await _pumpRouter(tester, router);
    expect(find.byType(MatchJoinedPhotos), findsOneWidget);
    expect(find.text('탐색 상세'), findsNothing);
  });

  testWidgets('사진이 위를 덮는 먹색 화면이고, 사용자 신고는 더보기에 있다', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          matchRepositoryProvider.overrideWithValue(
            _Repository(withPartner: true),
          ),
        ],
        child: MaterialApp(home: _page()),
      ),
    );
    await tester.pumpAndSettle();

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(scaffold.backgroundColor, DalmColors.darkBackground);
    expect(scaffold.extendBodyBehindAppBar, isTrue);
    expect(
      tester.widget<MatchJoinedPhotos>(find.byType(MatchJoinedPhotos)).bleed,
      isTrue,
    );
    // 사진이 화면 맨 위부터 시작한다.
    expect(tester.getTopLeft(find.byType(MatchJoinedPhotos)).dy, 0);
    expect(find.text('사용자 신고'), findsNothing);

    await tester.tap(find.byTooltip('더보기'));
    await tester.pumpAndSettle();
    expect(find.text('사용자 신고'), findsOneWidget);
  });

  for (final (screen, permission) in [
    for (final screen in const [
      (name: 'iPhone 17 Pro', size: Size(402, 874), top: 62.0, bottom: 34.0),
      (name: 'iPhone SE', size: Size(375, 667), top: 20.0, bottom: 0.0),
    ])
      for (final permission in const [
        PostcardPermission.canSend,
        PostcardPermission.waitingForReply,
        PostcardPermission.blocked,
      ])
        (screen, permission),
  ]) {
    testWidgets('${screen.name} ${permission.name}: 평가 줄까지 스크롤 없이 한 화면에 들어온다', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 3;
      tester.view.physicalSize = screen.size * 3;
      tester.view.padding = FakeViewPadding(
        top: screen.top * 3,
        bottom: screen.bottom * 3,
      );
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            matchRepositoryProvider.overrideWithValue(
              _Repository(
                permission: permission,
                scores: const {
                  'scene': .87,
                  'object': .63,
                  'composition': .2,
                  'color': .09,
                  'mood': .91,
                },
              ),
            ),
          ],
          child: MaterialApp(home: _page()),
        ),
      );
      await tester.pumpAndSettle();

      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      expect(position.maxScrollExtent, 0);
      expect(find.byType(MatchSimilarityRadar), findsOneWidget);
      final prompt = find.text('두 장면이 닮아 보이나요?');
      expect(prompt.hitTestable(), findsOneWidget);
      expect(
        tester
            .getSize(
              find.ancestor(of: prompt, matching: find.byType(TextButton)),
            )
            .height,
        greaterThanOrEqualTo(44),
      );
      expect(tester.takeException(), isNull);
    });
  }

  for (final scale in const [1.0, 1.3, 2.0, 3.0]) {
    testWidgets('평가 줄의 실제 높이가 계산과 같다 (글자 $scale배)', (tester) async {
      late double expected;
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: Center(
              child: SizedBox(
                width: 320,
                child: Builder(
                  builder: (context) {
                    expected = MatchRatingPrompt.heightFor(context, 320);
                    return MatchRatingPrompt(onPressed: () {});
                  },
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(TextButton)).height, expected);
    });
  }

  testWidgets('조회 실패 후 재시도한다', (tester) async {
    final repository = _Repository()..fail = true;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [matchRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(home: _page()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('닮은 순간을 불러오지 못했어요.'), findsOneWidget);
    repository.fail = false;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(find.byType(MatchJoinedPhotos), findsOneWidget);
    expect(repository.calls, ['match-1', 'match-1']);
  });
}

MatchDetailPage _page() => MatchDetailPage(
  matchId: 'match-1',
  onPostcardWrite: () {},
  onRate: () {},
  onReportPhoto: () {},
);

GoRouter _router() =>
    GoRouter(initialLocation: '/matches/match-1', routes: matchRootRoutes);

Future<void> _pumpRouter(WidgetTester tester, GoRouter router) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [matchRepositoryProvider.overrideWithValue(_Repository())],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

const _explanation = '창 너머 풍경과 손에 쥔 작은 물건이 닮았어요.';

final class _Repository implements MatchRepository {
  _Repository({
    this.scores = const {},
    this.withPartner = false,
    this.permission = PostcardPermission.canSend,
  });
  final Map<String, double> scores;
  final PostcardPermission permission;
  final bool withPartner;
  final calls = <String>[];
  bool fail = false;

  @override
  Future<MatchDetail> getMatchDetail(String matchId) async {
    calls.add(matchId);
    if (fail) throw Exception('조회 실패');
    final detail = MatchDetail.preview(
      id: matchId,
      myPhotoId: 'photo-1',
      myImageUrl: 'https://example.com/photo.jpg',
      partnerImageUrl: 'https://example.com/partner.jpg',
      similarityScores: scores,
      explanation: _explanation,
      matchedAt: DateTime(2026, 8, 6),
      postcardPermission: permission,
    );
    if (!withPartner) return detail;
    return MatchDetail(
      matchId: detail.matchId,
      myPhoto: detail.myPhoto,
      partnerPhoto: detail.partnerPhoto,
      partner: const MatchPartner(
        id: 'partner-1',
        nickname: '낯선 이',
        profileImageUrl: null,
      ),
      explanation: detail.explanation,
      matchedAt: detail.matchedAt,
      postcardPermission: detail.postcardPermission,
    );
  }
}
