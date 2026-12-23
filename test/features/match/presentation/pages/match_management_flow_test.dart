import 'dart:async';

import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/features/home/data/providers/home_data_providers.dart';
import 'package:dalm/features/home/domain/entities/home_overview.dart';
import 'package:dalm/features/home/domain/repositories/home_repository.dart';
import 'package:dalm/features/home/presentation/view_models/home_view_model.dart';
import 'package:dalm/features/match/data/providers/match_data_providers.dart';
import 'package:dalm/features/match/domain/entities/match_detail.dart';
import 'package:dalm/features/match/domain/repositories/match_repository.dart';
import 'package:dalm/features/match/presentation/pages/match_detail_page.dart';
import 'package:dalm/features/match/presentation/routes/match_routes.dart';
import 'package:dalm/features/match/presentation/views/match_evaluation_screen.dart';
import 'package:dalm/features/safety/data/providers/safety_data_providers.dart';
import 'package:dalm/features/safety/domain/entities/report.dart';
import 'package:dalm/features/safety/domain/repositories/safety_repository.dart';
import 'package:dalm/features/safety/presentation/views/photo_report_complete_screen.dart';
import 'package:dalm/features/safety/presentation/views/photo_report_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('평가', () {
    testWidgets('설명 아래 질문에서 평가하고 상세로 돌아온다. 다시 평가할 수도 있다', (tester) async {
      final app = await _pump(tester);

      await tester.tap(find.text('두 장면이 닮아 보이나요?'));
      await tester.pumpAndSettle();
      expect(find.byType(MatchEvaluationScreen), findsOneWidget);
      await _rate(tester, '조금 닮았어요');

      expect(app.ratings, [('match-1', 'SOMEWHAT_SIMILAR')]);
      expect(find.byType(MatchEvaluationScreen), findsNothing);
      expect(find.byType(MatchDetailPage), findsOneWidget);
      expect(find.text('평가를 보냈어요.'), findsOneWidget);

      await tester.tap(find.byTooltip('더보기'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('rateMatch')));
      await tester.pumpAndSettle();
      await _rate(tester, '전혀 닮지 않았어요');

      expect(app.ratings.last, ('match-1', 'DISLIKE'));
      expect(find.byType(MatchDetailPage), findsOneWidget);
      // 상세 아래에 있던 화면까지 닫히지 않는다.
      expect(app.router.canPop(), isTrue);
    });

    testWidgets('저장에 실패하면 화면에 남아 다시 보낼 수 있다', (tester) async {
      final app = await _pump(tester, ratingError: Exception('실패'));
      unawaited(app.router.push(MatchRouteLocations.evaluation('match-1')));
      await tester.pumpAndSettle();
      await _rate(tester, '정말 닮았어요');

      expect(find.text('평가를 저장하지 못했어요. 다시 시도해주세요.'), findsOneWidget);
      expect(find.byType(MatchEvaluationScreen), findsOneWidget);

      app.ratingError = null;
      await tester.tap(find.text('평가 보내기'));
      await tester.pumpAndSettle();
      expect(app.ratings, [('match-1', 'LIKE')]);
      expect(find.byType(MatchDetailPage), findsOneWidget);
    });

    testWidgets('돌아갈 화면이 없으면 홈으로 간다', (tester) async {
      await _pump(tester, initialLocation: '/rate-only');
      await _rate(tester, '잘 모르겠어요');
      expect(find.text('홈 화면'), findsOneWidget);
    });

    testWidgets('불러오지 못하면 저절로 되풀이하지 않고 다시 시도를 보여 준다', (tester) async {
      final app = await _pump(tester, open: false);
      app.matches.fail = true;
      unawaited(app.router.push(MatchRouteLocations.evaluation('match-1')));
      await tester.pumpAndSettle();
      expect(find.text('매칭 정보를 불러오지 못했어요.'), findsOneWidget);
      expect(app.matches.calls, 1);

      app.matches.fail = false;
      await tester.tap(find.text('다시 시도'));
      await tester.pumpAndSettle();
      expect(find.text('평가 보내기'), findsOneWidget);
    });

    testWidgets('보내는 동안에는 뒤로 나가지 않는다', (tester) async {
      final app = await _pump(tester);
      final gate = Completer<void>();
      app.ratingGate = gate;
      unawaited(app.router.push(MatchRouteLocations.evaluation('match-1')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('정말 닮았어요'), 100);
      await tester.tap(find.text('정말 닮았어요'));
      await tester.pump();
      await tester.tap(find.text('평가 보내기'));
      await tester.pump();
      await tester.tap(find.byTooltip('뒤로 가기').last);
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(MatchEvaluationScreen), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(MatchDetailPage), findsOneWidget);
      expect(app.router.canPop(), isTrue);
    });
  });

  group('더보기', () {
    testWidgets('평가, 숨기기, 사진 신고, 사용자 신고, 차단이 차례로 있다', (tester) async {
      await _pump(tester);
      await tester.tap(find.byTooltip('더보기'));
      await tester.pumpAndSettle();

      final tops = [
        for (final key in const [
          'rateMatch',
          'hideMatch',
          'reportMatchPhoto',
          'reportMatchUser',
          'blockMatchUser',
        ])
          tester.getTopLeft(find.byKey(Key(key))).dy,
      ];
      expect(tops, [...tops]..sort());
      // 신고하면 차단도 된다는 안내를 잃지 않는다.
      expect(find.text('신고가 접수되면 상대도 함께 차단돼요.'), findsOneWidget);
    });

    testWidgets('상대를 몰라도 숨기기와 사진 신고는 남는다', (tester) async {
      final app = await _pump(tester, withPartner: false);
      await tester.tap(find.byTooltip('더보기'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('hideMatch')), findsOneWidget);
      expect(find.byKey(const Key('reportMatchPhoto')), findsOneWidget);
      expect(find.byKey(const Key('reportMatchUser')), findsNothing);
      expect(find.byKey(const Key('blockMatchUser')), findsNothing);

      await tester.tap(find.byKey(const Key('hideMatch')));
      await tester.pumpAndSettle();
      expect(app.visibility, [('match-1', true)]);
      expect(find.text('순간들 화면'), findsOneWidget);
    });

    testWidgets('평가 화면의 더보기에는 평가 줄이 없다', (tester) async {
      final app = await _pump(tester);
      unawaited(app.router.push(MatchRouteLocations.evaluation('match-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('더보기').last);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('rateMatch')), findsNothing);
      expect(find.byKey(const Key('blockMatchUser')), findsOneWidget);
    });

    testWidgets('숨기면 홈을 다시 불러오고 순간들로 간다', (tester) async {
      final app = await _pump(tester);
      final before = app.home.calls;
      await _tapMore(tester, 'hideMatch');
      expect(app.visibility, [('match-1', true)]);
      expect(find.text('순간들 화면'), findsOneWidget);
      expect(app.home.calls, before + 1);
    });

    testWidgets('숨기지 못하면 상세에 남아 까닭을 알린다', (tester) async {
      await _pump(tester, visibilityError: Exception('실패'));
      await _tapMore(tester, 'hideMatch');
      expect(find.text('이 순간을 숨기지 못했어요. 다시 시도해주세요.'), findsOneWidget);
      expect(find.byType(MatchDetailPage), findsOneWidget);
    });

    testWidgets('차단은 한 번 더 묻고, 차단하면 순간들로 간다', (tester) async {
      final app = await _pump(tester);
      await _tapMore(tester, 'blockMatchUser');
      expect(app.safety.blocked, isEmpty);
      await tester.tap(find.text('차단하기'));
      await tester.pumpAndSettle();
      expect(app.safety.blocked, ['partner-1']);
      expect(find.text('순간들 화면'), findsOneWidget);
    });

    testWidgets('차단하지 못하면 상세에 남아 서버가 알린 까닭을 보여 준다', (tester) async {
      final app = await _pump(tester);
      app.safety.blockError = const NetworkException(
        type: NetworkExceptionType.badResponse,
        message: '이미 차단한 사용자',
        statusCode: 409,
      );
      await _tapMore(tester, 'blockMatchUser');
      await tester.tap(find.text('차단하기'));
      await tester.pumpAndSettle();
      expect(find.text('이미 차단한 사용자입니다.'), findsOneWidget);
      expect(find.byType(MatchDetailPage), findsOneWidget);
    });
  });

  group('사진 신고', () {
    Future<_App> openComplete(
      WidgetTester tester, {
      bool withPartner = true,
    }) async {
      final app = await _pump(tester, withPartner: withPartner);
      await _tapMore(tester, 'reportMatchPhoto');
      expect(find.byType(PhotoReportScreen), findsOneWidget);
      await tester.tap(find.text('신고 접수하기'));
      await tester.pumpAndSettle();
      expect(find.byType(PhotoReportCompleteScreen), findsOneWidget);
      return app;
    }

    testWidgets('신고 화면에서 뒤로 가면 상세로 돌아온다', (tester) async {
      final app = await _pump(tester);
      await _tapMore(tester, 'reportMatchPhoto');
      await tester.tap(find.byTooltip('뒤로 가기').last);
      await tester.pumpAndSettle();
      expect(find.byType(MatchDetailPage), findsOneWidget);
      expect(app.safety.reported, isEmpty);
    });

    testWidgets('상대 사진을 신고하고, 완료 화면에서 뒤로 가면 순간들이 나온다', (tester) async {
      final app = await openComplete(tester);
      expect(app.safety.reported, [(ReportTargetType.photo, 'photo-2')]);
      // 신고 내역과 같은 짧은 번호.
      expect(find.text('3FA85F64'), findsOneWidget);

      await tester.tap(find.byTooltip('뒤로 가기'));
      await tester.pumpAndSettle();
      expect(find.text('순간들 화면'), findsOneWidget);
      expect(find.byType(MatchDetailPage), findsNothing);
      expect(app.router.canPop(), isFalse);
    });

    testWidgets('완료 화면의 돌아가기는 순간들로 간다', (tester) async {
      await openComplete(tester);
      await tester.tap(find.text('순간들로 돌아가기'));
      await tester.pumpAndSettle();
      expect(find.text('순간들 화면'), findsOneWidget);
    });

    testWidgets('완료 화면에서 이어서 차단할 수 있다', (tester) async {
      final app = await openComplete(tester);
      await tester.tap(find.text('이 사용자도 차단하기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('차단하기'));
      await tester.pumpAndSettle();
      expect(app.safety.blocked, ['partner-1']);
      expect(find.text('순간들 화면'), findsOneWidget);
    });

    testWidgets('상대를 모르면 완료 화면에 차단 버튼이 없다', (tester) async {
      await openComplete(tester, withPartner: false);
      expect(find.text('이 사용자도 차단하기'), findsNothing);
      expect(find.text('순간들로 돌아가기'), findsOneWidget);
    });

    testWidgets('신고하지 못하면 화면에 남아 까닭을 알린다', (tester) async {
      final app = await _pump(tester);
      app.safety.reportError = const NetworkException(
        type: NetworkExceptionType.badResponse,
        message: '중복',
        statusCode: 409,
      );
      await _tapMore(tester, 'reportMatchPhoto');
      await tester.tap(find.text('신고 접수하기'));
      await tester.pumpAndSettle();
      expect(find.byType(PhotoReportScreen), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
    });
  });

  group('확인 기록', () {
    testWidgets('상세를 바로 열면 한 번만 기록하고 홈을 다시 불러온다', (tester) async {
      final app = await _pump(tester, open: false);
      expect(app.home.calls, 1);

      unawaited(app.router.push(MatchRouteLocations.detail('match-1')));
      await tester.pumpAndSettle();
      expect(app.viewed, ['match-1']);
      expect(app.home.calls, 2);

      // 같은 방문에서 상세를 다시 불러와도 또 보내지 않는다.
      app.container.invalidate(matchRepositoryProvider);
      await tester.pumpAndSettle();
      expect(app.viewed, ['match-1']);
    });

    testWidgets('상세를 불러오지 못하면 기록하지 않는다', (tester) async {
      final app = await _pump(tester, open: false);
      app.matches.fail = true;
      unawaited(app.router.push(MatchRouteLocations.detail('match-1')));
      await tester.pumpAndSettle();
      expect(app.viewed, isEmpty);

      app.matches.fail = false;
      await tester.tap(find.text('다시 시도'));
      await tester.pumpAndSettle();
      expect(app.viewed, ['match-1']);
    });

    testWidgets('기록에 실패해도 상세는 그대로 보인다', (tester) async {
      final app = await _pump(tester, viewedError: Exception('실패'));
      expect(find.byType(MatchDetailPage), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(app.home.calls, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('응답이 오기 전에 나가도 홈은 새 상태로 바뀐다', (tester) async {
      final app = await _pump(tester, open: false);
      final gate = Completer<void>();
      app.viewedGate = gate;
      unawaited(app.router.push(MatchRouteLocations.detail('match-1')));
      await tester.pumpAndSettle();
      app.router.pop();
      await tester.pumpAndSettle();
      expect(app.home.calls, 1);

      gate.complete();
      await tester.pumpAndSettle();
      expect(app.home.calls, 2);
    });
  });
}

Future<void> _tapMore(WidgetTester tester, String key) async {
  await tester.tap(find.byTooltip('더보기'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

Future<void> _rate(WidgetTester tester, String option) async {
  await tester.scrollUntilVisible(find.text(option), 100);
  await tester.tap(find.text(option));
  await tester.pump();
  await tester.tap(find.text('평가 보내기'));
  await tester.pumpAndSettle();
}

/// 순간들 화면에서 매칭 상세를 연 상태로 시작한다.
Future<_App> _pump(
  WidgetTester tester, {
  bool withPartner = true,
  bool open = true,
  String initialLocation = AppRoutes.moments,
  Object? ratingError,
  Object? visibilityError,
  Object? viewedError,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(402, 874);
  addTearDown(tester.view.reset);

  final app = _App(
    matches: _MatchRepository(withPartner: withPartner),
    router: GoRouter(
      initialLocation: initialLocation,
      routes: [
        for (final (path, name) in [
          (AppRoutes.home, '홈 화면'),
          (AppRoutes.moments, '순간들 화면'),
        ])
          GoRoute(
            path: path,
            builder: (_, _) => Scaffold(body: Text(name)),
          ),
        GoRoute(
          path: '/rate-only',
          builder: (_, _) =>
              MatchEvaluationScreen(matchId: 'match-1', onReport: () {}),
        ),
        ...matchRootRoutes,
      ],
    ),
  )..ratingError = ratingError;
  addTearDown(app.router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        homeRepositoryProvider.overrideWithValue(app.home),
        matchRepositoryProvider.overrideWith((ref) => app.matches),
        safetyRepositoryProvider.overrideWithValue(app.safety),
        setMatchRatingProvider.overrideWithValue((id, rating) async {
          await app.ratingGate?.future;
          if (app.ratingError case final error?) throw error;
          app.ratings.add((id, rating));
        }),
        updateMatchVisibilityProvider.overrideWithValue((id, hidden) async {
          if (visibilityError != null) throw visibilityError;
          app.visibility.add((id, hidden));
        }),
        markMatchViewedProvider.overrideWithValue((id) async {
          await app.viewedGate?.future;
          if (viewedError != null) throw viewedError;
          app.viewed.add(id);
        }),
      ],
      child: MaterialApp.router(routerConfig: app.router),
    ),
  );
  app.container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  // 홈 탭이 살아 있는 상태를 흉내 낸다.
  app.container.listen(homeViewModelProvider, (_, _) {});
  if (open && initialLocation == AppRoutes.moments) {
    unawaited(app.router.push(MatchRouteLocations.detail('match-1')));
  }
  await tester.pumpAndSettle();
  return app;
}

final class _App {
  _App({required this.matches, required this.router});

  final _MatchRepository matches;
  final GoRouter router;
  final home = _HomeRepository();
  final safety = _SafetyRepository();
  final ratings = <(String, String)>[];
  final visibility = <(String, bool)>[];
  final viewed = <String>[];
  late final ProviderContainer container;
  Object? ratingError;
  Completer<void>? ratingGate;
  Completer<void>? viewedGate;
}

final class _HomeRepository implements HomeRepository {
  int calls = 0;

  @override
  Future<HomeOverview> getHomeOverview() async {
    calls++;
    return const HomeOverview(
      canRegister: true,
      todayPhoto: null,
      searchingMoments: [],
      recentMatch: null,
      unviewedMatchCount: 0,
    );
  }
}

final class _SafetyRepository implements SafetyRepository {
  final blocked = <String>[];
  final reported = <(ReportTargetType, String)>[];
  Object? blockError;
  Object? reportError;

  @override
  Future<void> blockUser(String userId) async {
    if (blockError case final error?) throw error;
    blocked.add(userId);
  }

  @override
  Future<Report> report({
    required ReportTargetType targetType,
    required String targetId,
    required String reasonCode,
    String? detail,
  }) async {
    if (reportError case final error?) throw error;
    reported.add((targetType, targetId));
    return Report(
      id: '3fa85f64-5717-4562-b3fc-2c963f66afa6',
      targetType: targetType.apiValue,
      targetId: targetId,
      reasonCode: reasonCode,
      status: 'PENDING',
      createdAt: DateTime(2026, 8, 7),
    );
  }
}

final class _MatchRepository implements MatchRepository {
  _MatchRepository({required this.withPartner});

  final bool withPartner;
  bool fail = false;
  int calls = 0;

  @override
  Future<MatchDetail> getMatchDetail(String matchId) async {
    calls++;
    if (fail) throw Exception('조회 실패');
    MatchPhoto photo(String id) => MatchPhoto(
      id: id,
      imageUrl: 'https://example.com/$id.jpg',
      registeredAt: DateTime(2026, 8, 6),
      deleted: false,
    );
    return MatchDetail(
      matchId: matchId,
      myPhoto: photo('photo-1'),
      partnerPhoto: photo('photo-2'),
      partner: withPartner
          ? const MatchPartner(
              id: 'partner-1',
              nickname: '낯선 이',
              profileImageUrl: null,
            )
          : null,
      explanation: '창 너머 풍경이 닮았어요.',
      matchedAt: DateTime(2026, 8, 6),
      postcardPermission: PostcardPermission.canSend,
    );
  }
}
