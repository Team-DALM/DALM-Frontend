import 'dart:async';

import 'package:dalm/app/app.dart';
import 'package:dalm/app/router/app_router.dart';
import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/core/network/retry_policy.dart';
import 'package:dalm/core/storage/token_storage_provider.dart';
import 'package:dalm/features/match/data/providers/match_data_providers.dart';
import 'package:dalm/features/match/domain/entities/match_detail.dart';
import 'package:dalm/features/match/domain/repositories/match_repository.dart';
import 'package:dalm/features/match/presentation/view_models/match_detail_view_model.dart';
import 'package:dalm/features/moment/data/providers/moment_data_providers.dart';
import 'package:dalm/features/moment/domain/entities/moment_page.dart';
import 'package:dalm/features/moment/domain/entities/moment_status.dart';
import 'package:dalm/features/moment/domain/entities/moment_summary.dart';
import 'package:dalm/features/moment/domain/repositories/moment_repository.dart';
import 'package:dalm/features/moment/presentation/routes/moment_routes.dart';
import 'package:dalm/features/moment/presentation/view_models/moment_list_view_model.dart';
import 'package:dalm/features/moment/presentation/widgets/moment_gallery_tile.dart';
import 'package:dalm/features/notification/presentation/providers/unread_notification_count_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final provider = momentListViewModelProvider(MomentStatus.searching);
  List<String> ids(ProviderContainer container) => [
    for (final item in container.read(provider).requireValue.items)
      item.photoId,
  ];

  group('MomentListViewModel.refresh', () {
    late _Server server;
    late ProviderContainer container;
    setUp(() {
      server = _Server(130);
      container = ProviderContainer.test(
        overrides: [momentRepositoryProvider.overrideWithValue(server)],
      );
    });

    test('이미 불러온 개수만큼 서버 한도 안에서 다시 읽고 바뀐 순간을 바로잡는다', () async {
      await container.read(provider.future);
      final notifier = container.read(provider.notifier);
      for (var i = 0; i < 3; i++) {
        await notifier.loadMore();
      }
      expect(ids(container), hasLength(80));

      // 그 사이 하나는 지워지고 새 순간이 하나 올라왔다.
      server.photos
        ..remove('p3')
        ..insert(0, 'new');
      server.sizes.clear();
      expect(await notifier.refresh(), isTrue);
      expect(server.sizes, [50, 30]);
      expect(ids(container), server.photos.take(80));

      // 이어서 다음 페이지를 불러와도 빠지거나 겹치지 않는다.
      await notifier.loadMore();
      expect(ids(container), server.photos.take(100));
    });

    test('다시 받지 못하면 보여 주던 목록을 두고 false를 돌려준다', () async {
      await container.read(provider.future);
      final notifier = container.read(provider.notifier);
      await notifier.loadMore();
      server.fail = true;
      final refreshing = notifier.refresh();
      // 받는 동안에도 로딩으로 바꾸지 않는다.
      expect(container.read(provider).isLoading, isFalse);
      expect(await refreshing, isFalse);
      expect(container.read(provider).hasError, isFalse);
      expect(ids(container), hasLength(40));
    });

    test('다시 받는 동안 다음 페이지를 불러오면 그 목록을 덮어쓰지 않는다', () async {
      await container.read(provider.future);
      final notifier = container.read(provider.notifier);
      final gate = server.gate = Completer<void>();
      final refreshing = notifier.refresh();
      server.gate = null;
      await notifier.loadMore();
      gate.complete();
      expect(await refreshing, isTrue);
      expect(ids(container), hasLength(40));
    });

    test('보여 줄 목록이 없을 때 받지 못하면 오류로 남긴다', () async {
      server.fail = true;
      container.listen(provider, (_, _) {});
      await container.read(provider.notifier).refresh();
      expect(container.read(provider).hasError, isTrue);
      expect(container.read(provider).hasValue, isFalse);
    });
  });

  test('목록을 다시 받으면 실패했던 상대 사진 조회도 다시 한다', () async {
    final matches = _Matches()..fail = true;
    final container = ProviderContainer.test(
      overrides: [
        momentRepositoryProvider.overrideWithValue(_Server(1)),
        matchRepositoryProvider.overrideWithValue(matches),
      ],
    );
    final list = momentListViewModelProvider(MomentStatus.matched);
    final detail = matchDetailViewModelProvider('match-p0');
    container.listen(detail, (_, _) {}, onError: (_, _) {});
    await container.read(list.future);
    await expectLater(container.read(detail.future), throwsA(anything));

    matches.fail = false;
    await container.read(list.notifier).refresh();
    await container.read(detail.future);
    expect(matches.requests, 2);

    // 이미 받은 상세는 다시 요청하지 않는다.
    await container.read(list.notifier).refresh();
    await container.read(detail.future);
    expect(matches.requests, 2);
  });

  testWidgets('모두 보기에서 사진을 보고 돌아와도 이어 불러온 목록과 자리가 남는다', (tester) async {
    final server = _Server(50);
    final container = await _pumpApp(tester, server);
    container
        .read(appRouterProvider)
        .push<void>(MomentRouteLocations.browse(MomentStatus.searching));
    await tester.pumpAndSettle();
    final more = find.text('더 보기');
    await tester.dragUntilVisible(
      more,
      find.byType(ListView),
      const Offset(0, -600),
    );
    await tester.pumpAndSettle();
    await tester.tap(more);
    await tester.pumpAndSettle();
    expect(ids(container), hasLength(40));

    final tile = find.byKey(const ValueKey('p24'));
    await tester.dragUntilVisible(
      tile,
      find.byType(ListView),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    final position = tester.getTopLeft(tile);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(find.byType(MomentGalleryTile), findsNothing);

    container.read(appRouterProvider).pop();
    await tester.pumpAndSettle();
    expect(ids(container), hasLength(40));
    expect(tester.getTopLeft(tile), position);
    expect(tester.takeException(), isNull);
  });

  testWidgets('계정이나 월이 바뀐 뒤 받지 못하면 앞의 목록을 보여 주지 않는다', (tester) async {
    final server = _Server(3);
    final container = await _pumpApp(tester, server);
    final tile = find.byKey(const ValueKey('p0'));
    expect(tile, findsWidgets);

    server.fail = true;
    container.read(momentMonthProvider.notifier).select('2026-08');
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(tile, findsNothing);
    expect(find.text('다시 시도'), findsNWidgets(3));

    server.fail = false;
    container.read(momentMonthProvider.notifier).select(null);
    await tester.pumpAndSettle();
    expect(tile, findsWidgets);

    // 다른 계정으로 로그인하면 저장소부터 새로 만든다.
    server.fail = true;
    container.read(accountSessionProvider.notifier).reset();
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(tile, findsNothing);
    expect(find.text('다시 시도'), findsNWidgets(3));
  });

  testWidgets('앱으로 돌아와 다시 받지 못해도 순간들이 남고, 당겼을 때만 알린다', (tester) async {
    final server = _Server(3);
    await _pumpApp(tester, server);
    final tile = find.byKey(const ValueKey('p0'));
    expect(tile, findsWidgets);

    server.fail = true;
    final requests = server.sizes.length;
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    // 자동 재시도가 도는 동안에도 사라지지 않아야 한다.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      expect(tile, findsWidgets);
    }
    expect(server.sizes.length, requests + 3);
    expect(find.text('새로 불러오지 못했어요.'), findsNothing);

    await tester.drag(find.byType(ListView).first, const Offset(0, 500));
    await tester.pumpAndSettle();
    expect(tile, findsWidgets);
    expect(find.text('다시 시도'), findsNothing);
    expect(find.text('새로 불러오지 못했어요.'), findsOneWidget);
  });
}

Future<ProviderContainer> _pumpApp(WidgetTester tester, _Server server) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
  final container = ProviderContainer.test(
    retry: dalmRetry,
    overrides: [
      appInitialLocationProvider.overrideWithValue(AppRoutes.moments),
      momentRepositoryProvider.overrideWith((ref) {
        ref.watch(accountSessionProvider);
        return _Account(server);
      }),
      matchRepositoryProvider.overrideWithValue(_Matches()),
      unreadNotificationCountProvider.overrideWithBuild((_, _) async => 0),
    ],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const DalmApp()),
  );
  await tester.pumpAndSettle();
  return container;
}

/// 커서와 최대 개수(50)를 지키는 서버.
final class _Server implements MomentRepository {
  _Server(int count) : photos = [for (var i = 0; i < count; i++) 'p$i'];

  final List<String> photos;
  final sizes = <int>[];
  bool fail = false;
  Completer<void>? gate;

  @override
  Future<MomentPage> getMoments({
    required MomentStatus status,
    String? month,
    String? cursor,
    int size = 20,
  }) async {
    sizes.add(size);
    await gate?.future;
    if (fail) {
      throw const NetworkException(
        type: NetworkExceptionType.connection,
        message: '연결 끊김',
      );
    }
    if (size < 1 || size > 50) throw ArgumentError.value(size, 'size');
    final start = cursor == null ? 0 : photos.indexOf(cursor) + 1;
    final page = photos.skip(start).take(size).toList();
    final hasNext = start + page.length < photos.length;
    final matched = status == MomentStatus.matched;
    return MomentPage(
      items: [
        for (final id in page)
          MomentSummary(
            photoId: id,
            imageUrl: 'https://example.com/$id.jpg',
            aiTitle: '순간 $id',
            status: status,
            registeredAt: DateTime.utc(2026, 9, 15),
            remainingDays: status == MomentStatus.searching ? 4 : null,
            matchId: matched ? 'match-$id' : null,
          ),
      ],
      hasNext: hasNext,
      nextCursor: hasNext ? page.last : null,
      totalCount: photos.length,
    );
  }
}

/// 계정마다 새로 만드는 저장소.
final class _Account implements MomentRepository {
  _Account(this._server);

  final _Server _server;

  @override
  Future<MomentPage> getMoments({
    required MomentStatus status,
    String? month,
    String? cursor,
    int size = 20,
  }) => _server.getMoments(
    status: status,
    month: month,
    cursor: cursor,
    size: size,
  );
}

final class _Matches extends Fake implements MatchRepository {
  bool fail = false;
  int requests = 0;

  @override
  Future<MatchDetail> getMatchDetail(String matchId) async {
    requests++;
    if (fail) throw Exception('연결 끊김');
    return MatchDetail.preview(
      id: matchId,
      myPhotoId: 'mine',
      myImageUrl: 'https://example.com/mine.jpg',
      partnerImageUrl: 'https://example.com/partner.jpg',
      matchedAt: DateTime.utc(2026, 9, 15),
      explanation: '',
      postcardPermission: PostcardPermission.canSend,
    );
  }
}
