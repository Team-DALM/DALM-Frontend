import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/app/router/app_router.dart';
import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/features/match/data/providers/match_data_providers.dart';
import 'package:dalm/features/match/domain/entities/match_detail.dart';
import 'package:dalm/features/match/domain/repositories/match_repository.dart';
import 'package:dalm/features/postcard/data/providers/postcard_data_providers.dart'
    as compose;
import 'package:dalm/features/postcard/domain/entities/postcard.dart' as sent;
import 'package:dalm/features/postcard/domain/postcard_repository.dart';
import 'package:dalm/features/postcard/domain/repositories/postcard_repository.dart'
    as compose_repository;
import 'package:dalm/features/postcard/presentation/postcard_providers.dart';
import 'package:dalm/features/postcard/presentation/routes/postcard_routes.dart';
import 'package:dalm/features/postcard/presentation/widgets/postcard_letter.dart';
import 'package:dalm/features/safety/data/providers/safety_data_providers.dart';
import 'package:dalm/features/safety/domain/entities/report.dart';
import 'package:dalm/features/safety/domain/repositories/safety_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('읽지 않은 엽서만 크게 표시하고 봉인을 열면 목록으로 옮긴다', (tester) async {
    final repository = _ArchiveRepository();
    await _openApp(tester, repository, _MatchRepository());
    expect(find.text('DALM'), findsNothing);
    expect(find.textContaining('지난 엽서'), findsNothing);
    expect(find.textContaining('새 엽서 도착'), findsOneWidget);
    expect(find.text('다른 매칭의 엽서'), findsNothing);
    expect(repository.readIds, isEmpty);
    await tester.tap(find.text('봉인을 뜯어 엽서 열기'));
    await tester.pumpAndSettle();
    // 봉한 봉투부터 보여 주고, 봉인을 떼야 읽은 것이 된다.
    expect(find.text('바람 님에게서\n엽서가 왔어요'), findsOneWidget);
    expect(find.text('봉인을 누르면 엽서가 열려요.'), findsOneWidget);
    expect(find.byTooltip('더보기'), findsNothing);
    expect(repository.readIds, isEmpty);
    await _breakSeal(tester);
    expect(repository.readIds, ['received-other']);
    expect(_letters(tester), ['다른 매칭의 엽서']);
    expect(find.text('봉인을 누르면 엽서가 열려요.'), findsNothing);
    await tester.tap(find.byTooltip('뒤로 가기'));
    await tester.pumpAndSettle();
    expect(find.textContaining('새 엽서 도착'), findsNothing);
    expect(find.text('봉인을 뜯어 엽서 열기'), findsNothing);
    // 새 엽서가 없어도 맨 위 카드 자리는 남는다.
    expect(find.byKey(const Key('postcard-quiet-card')), findsOneWidget);
    expect(find.text('새로 도착한 엽서가\n없어요'), findsOneWidget);
    expect(find.text('답장할 차례인 엽서가 1장 있어요.'), findsOneWidget);
    expect(find.text('답장할 차례 1'), findsOneWidget);
    expect(find.text('답장을 기다리는 중 1'), findsOneWidget);
    expect(find.text('다른 매칭의 엽서'), findsOneWidget);
  });

  testWidgets('주고받은 엽서가 없으면 맨 위 카드에서 순간들로 보낸다', (tester) async {
    await _openApp(
      tester,
      _ArchiveRepository()..empty = true,
      _MatchRepository(),
    );
    expect(find.byKey(const Key('postcard-empty-card')), findsOneWidget);
    expect(find.text('아직 주고받은 엽서가\n없어요'), findsOneWidget);
    expect(find.byKey(const Key('postcard-quiet-card')), findsNothing);
    await tester.tap(find.text('순간들 보러 가기'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('postcard-empty-card')), findsNothing);
    expect(find.text('전체 기간'), findsOneWidget);
  });

  testWidgets('매칭당 최신 엽서 하나를 미리 보고 상세에서 전체 엽서를 읽는다', (tester) async {
    final repository = _ArchiveRepository()..failNextPage = true;
    final match = _MatchRepository();
    await _openApp(tester, repository, match);

    expect(find.text('엽서함'), findsWidgets);
    expect(find.byType(TabBar), findsNothing);
    expect(repository.receivedCursors, [null]);
    await tester.ensureVisible(find.text('이전 엽서 더 보기'));
    await tester.tap(find.text('이전 엽서 더 보기'));
    await tester.pumpAndSettle();
    expect(find.text('최근에 보낸 엽서'), findsOneWidget);
    await tester.ensureVisible(find.text('불러오지 못한 엽서 다시 시도'));
    await tester.tap(find.text('불러오지 못한 엽서 다시 시도'));
    await tester.pumpAndSettle();
    expect(repository.receivedCursors, [null, 'next', 'next']);
    expect(find.byIcon(Icons.circle), findsOneWidget);
    expect(find.text('최근에 보낸 엽서'), findsOneWidget);
    expect(find.textContaining('먼저 받은 엽서'), findsNothing);
    expect(find.textContaining('새 엽서 도착'), findsOneWidget);
    await tester.ensureVisible(find.text('최근에 보낸 엽서'));
    await tester.tap(find.textContaining('최근에 보낸 엽서'));
    await tester.pumpAndSettle();

    expect(find.text('주고받은 엽서'), findsOneWidget);
    // 보낸 엽서는 펼친 편지지로, 읽지 않은 엽서는 봉한 봉투로 놓인다.
    final received = find.byKey(const ValueKey('received-old'));
    final sent = find.byKey(const ValueKey('sent-latest'));
    expect(
      tester.getTopLeft(sent).dy,
      lessThan(tester.getTopLeft(received).dy),
    );
    expect(_letters(tester), ['최근에 보낸 엽서']);
    expect(repository.readIds, isEmpty);
    expect(find.byTooltip('더보기'), findsNothing);
    expect(find.text('답장 쓰기'), findsNothing);
    expect(find.text('상대의 엽서를 기다리고 있어요.'), findsOneWidget);

    await tester.tap(received);
    await tester.pumpAndSettle();
    expect(repository.readIds, isEmpty);
    await _breakSeal(tester);
    expect(repository.readIds, ['received-old']);
    expect(_letters(tester), ['먼저 받은 엽서']);

    await tester.tap(find.byTooltip('더보기'));
    await tester.pumpAndSettle();
    // 대화에서 연 엽서에는 대화로 가는 줄을 두지 않는다.
    expect(find.text('주고받은 엽서 보기'), findsNothing);
    await tester.tap(find.text('이 엽서 신고'));
    await tester.pumpAndSettle();
    expect(find.text('엽서 신고'), findsOneWidget);
    expect(find.text('불쾌하거나 부적절한 엽서'), findsOneWidget);
    await tester.tap(find.byTooltip('뒤로 가기'));
    await tester.pumpAndSettle();

    // 돌아온 대화에도 펼친 편지지로 바뀌어 있다.
    await tester.tap(find.byTooltip('뒤로 가기'));
    await tester.pumpAndSettle();
    expect(find.text('주고받은 엽서'), findsOneWidget);
    expect(_letters(tester), ['최근에 보낸 엽서', '먼저 받은 엽서']);
    expect(find.byTooltip('더보기'), findsOneWidget);

    await tester.tap(find.byTooltip('뒤로 가기'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.circle), findsNothing);
    expect(find.textContaining('새 엽서 도착'), findsOneWidget);
  });

  testWidgets('긴 대화는 최신순으로 놓이고 맨 아래까지 내려 본다', (tester) async {
    final repository = _ArchiveRepository()
      ..extraSentCount = 35
      ..readIds.add('received-old');
    await _openApp(tester, repository, _MatchRepository());
    _push(tester, PostcardRouteLocations.thread('match-one'));
    await tester.pumpAndSettle();

    _expectNewestFirst(tester, ['sent-extra-34', 'sent-extra-33']);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('received-old')),
      400,
      scrollable: _threadScroll,
    );
    _expectNewestFirst(tester, ['sent-latest', 'received-old']);
    expect(repository.conversations, ['match-one']);
  });

  testWidgets('이미 읽은 엽서는 봉투 없이 펼친 채로 연다', (tester) async {
    final repository = _ArchiveRepository()..readIds.add('received-old');
    await _openApp(tester, repository, _MatchRepository());
    _push(tester, PostcardRouteLocations.detail('received-old'));
    await tester.pumpAndSettle();

    expect(_seal, findsNothing);
    expect(find.text('봉인을 누르면 엽서가 열려요.'), findsNothing);
    expect(_letters(tester), ['먼저 받은 엽서']);
    expect(repository.readIds, ['received-old']);

    await tester.tap(find.byTooltip('더보기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('주고받은 엽서 보기'));
    await tester.pumpAndSettle();
    expect(find.text('산책 님'), findsOneWidget);
    _expectNewestFirst(tester, ['sent-latest', 'received-old']);
  });

  testWidgets('읽음으로 바꾸지 못하면 펼친 편지에서 다시 시도한다', (tester) async {
    final repository = _ArchiveRepository()..failMarkRead = true;
    await _openApp(tester, repository, _MatchRepository());
    _push(tester, PostcardRouteLocations.detail('received-old'));
    await tester.pumpAndSettle();
    await _breakSeal(tester);
    expect(_letters(tester), ['먼저 받은 엽서']);

    repository.failMarkRead = false;
    await tester.tap(find.text('읽음 처리 다시 시도'));
    await tester.pumpAndSettle();
    expect(repository.readIds, ['received-old']);
    expect(find.text('읽음 처리 다시 시도'), findsNothing);
  });

  for (final (device, features) in const [
    ('안드로이드', FakeAccessibilityFeatures(disableAnimations: true)),
    ('아이폰', FakeAccessibilityFeatures(reduceMotion: true)),
  ]) {
    testWidgets('$device에서 움직임을 줄이면 봉인을 누르자마자 펼친다', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = features;
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await _openApp(tester, _ArchiveRepository(), _MatchRepository());
      _push(tester, PostcardRouteLocations.detail('received-old'));
      await tester.pumpAndSettle();
      await tester.tap(_seal);
      await tester.pump();
      expect(_seal, findsNothing);
      expect(find.byTooltip('더보기'), findsOneWidget);
      await tester.pumpAndSettle();
    });
  }

  for (final (size, textScale) in [
    (const Size(375, 667), 1.0),
    (const Size(375, 667), 2.0),
    (const Size(320, 568), 2.0),
    (const Size(402, 874), 3.0),
  ]) {
    testWidgets('$size, 글씨 $textScale배에서 봉투 안내와 기다림 안내가 잘리지 않는다', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _openApp(
        tester,
        _ArchiveRepository(),
        _MatchRepository(),
        size: size,
      );
      _push(tester, PostcardRouteLocations.detail('received-old'));
      await tester.pumpAndSettle();
      final envelope = tester.getRect(_seal);
      final hint = tester.getRect(find.text('봉인을 누르면 엽서가 열려요.'));
      expect(hint.bottom, lessThanOrEqualTo(size.height));
      expect(hint.top, greaterThan(envelope.bottom));

      await _breakSeal(tester);
      final waiting = find.text('상대의 엽서를 기다리고 있어요.');
      expect(
        tester.getSize(waiting).height,
        greaterThanOrEqualTo(
          tester
              .renderObject<RenderBox>(waiting)
              .getMinIntrinsicHeight(tester.getSize(waiting).width),
        ),
      );
      expect(tester.getRect(waiting).bottom, lessThanOrEqualTo(size.height));
    });
  }

  testWidgets('엽서 신고 접수 후 상세에서 엽서함으로 돌아갈 수 있다', (tester) async {
    final safety = _SafetyRepository();
    await _openApp(
      tester,
      _ArchiveRepository(),
      _MatchRepository(),
      safety: safety,
    );

    await tester.ensureVisible(find.text('최근에 보낸 엽서'));
    await tester.tap(find.textContaining('최근에 보낸 엽서'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('received-old')));
    await tester.pumpAndSettle();
    await _breakSeal(tester);
    await tester.tap(find.byTooltip('더보기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('이 엽서 신고'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('불쾌하거나 부적절한 엽서'));
    await tester.pumpAndSettle();

    final submit = find.text('신고 접수하기');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(safety.targetId, 'received-old');
    expect(find.text('신고 내역 상세'), findsOneWidget);

    await tester.tap(find.byTooltip('뒤로 가기'));
    await tester.pumpAndSettle();
    expect(_letters(tester), ['먼저 받은 엽서']);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('주고받은 엽서'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('엽서함'), findsWidgets);
  });

  testWidgets('받은 엽서에서 상대를 차단하면 엽서함으로 나가 목록을 다시 받는다', (tester) async {
    final repository = _ArchiveRepository()..readIds.add('received-old');
    final safety = _SafetyRepository()..onBlock = () => repository.empty = true;
    await _openApp(
      tester,
      repository,
      _MatchRepository()..partnerId = 'partner-1',
      safety: safety,
    );
    _push(tester, PostcardRouteLocations.thread('match-one'));
    await tester.pumpAndSettle();
    final requests = repository.archiveRequests;

    await tester.tap(find.byTooltip('더보기'));
    await tester.pumpAndSettle();
    expect(find.text('이 엽서 신고'), findsOneWidget);
    await tester.tap(find.text('익명 사용자 차단'));
    await tester.pumpAndSettle();
    expect(find.text('상대방을 차단할까요?'), findsOneWidget);
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    expect(safety.blockedIds, isEmpty);
    expect(find.text('주고받은 엽서'), findsOneWidget);

    await tester.tap(find.byTooltip('더보기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('익명 사용자 차단'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('차단하기'));
    await tester.pumpAndSettle();

    expect(safety.blockedIds, ['partner-1']);
    expect(find.text('주고받은 엽서'), findsNothing);
    expect(find.byKey(const Key('postcard-empty-card')), findsOneWidget);
    expect(repository.archiveRequests, requests + 1);
  });

  testWidgets('차단하지 못하면 화면에 남아 까닭을 알린다', (tester) async {
    final safety = _SafetyRepository()
      ..blockError = const NetworkException(
        type: NetworkExceptionType.badResponse,
        message: '서버 문구',
        statusCode: 404,
      );
    await _openApp(
      tester,
      _ArchiveRepository()..readIds.add('received-old'),
      _MatchRepository()..partnerId = 'partner-1',
      safety: safety,
    );
    _push(tester, PostcardRouteLocations.thread('match-one'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('더보기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('익명 사용자 차단'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('차단하기'));
    await tester.pumpAndSettle();

    expect(find.text('차단할 사용자를 찾을 수 없습니다.'), findsOneWidget);
    expect(find.text('주고받은 엽서'), findsOneWidget);
  });

  testWidgets('상대를 알 수 없으면 차단 줄을 두지 않는다', (tester) async {
    await _openApp(
      tester,
      _ArchiveRepository()..readIds.add('received-old'),
      _MatchRepository(),
    );
    _push(tester, PostcardRouteLocations.thread('match-one'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('더보기'));
    await tester.pumpAndSettle();

    expect(find.text('이 엽서 신고'), findsOneWidget);
    expect(find.text('익명 사용자 차단'), findsNothing);
  });

  testWidgets('알림의 엽서가 없어졌으면 재시도 대신 찾지 못했다고 알린다', (tester) async {
    final repository = _ArchiveRepository();
    await _openApp(tester, repository, _MatchRepository());
    repository.detailError = const NetworkException(
      type: NetworkExceptionType.badResponse,
      message: '엽서를 찾을 수 없습니다.',
      statusCode: 404,
      code: 'POSTCARD_NOT_FOUND',
    );
    _push(tester, PostcardRouteLocations.detail('gone'));
    await tester.pumpAndSettle();

    expect(find.text('엽서를 찾지 못했어요.'), findsOneWidget);
    expect(find.text('다시 시도'), findsNothing);
  });

  testWidgets('알림의 엽서를 연결 문제로 못 받으면 다시 시도로 연다', (tester) async {
    final repository = _ArchiveRepository();
    await _openApp(tester, repository, _MatchRepository());
    repository.detailError = const NetworkException(
      type: NetworkExceptionType.connection,
      message: '연결 오류',
    );
    _push(tester, PostcardRouteLocations.detail('received-old'));
    await tester.pumpAndSettle();
    expect(find.text('엽서를 찾지 못했어요.'), findsNothing);

    repository.detailError = null;
    expect(find.text('엽서를 불러오지 못했어요.'), findsOneWidget);
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(_seal, findsOneWidget);
    expect(find.text('산책 님에게서\n엽서가 왔어요'), findsOneWidget);
  });

  testWidgets('대화를 하나도 못 받으면 이전 엽서가 아니라 다시 시도를 권한다', (tester) async {
    final repository = _ArchiveRepository();
    await _openApp(tester, repository, _MatchRepository());
    repository.failConversation = true;
    _push(tester, PostcardRouteLocations.thread('match-one'));
    await tester.pumpAndSettle();
    expect(find.text('이전 엽서 더 보기'), findsNothing);

    repository.failConversation = false;
    await tester.tap(find.text('불러오지 못한 엽서 다시 시도'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('received-old')), findsOneWidget);
  });

  testWidgets('번역을 기다리는 받은 엽서는 몇 초 뒤 번역문을 먼저 보여 주고 원문과 바꿔 본다', (tester) async {
    final repository = _ArchiveRepository()..translateReceivedOld = true;
    await _openApp(tester, repository, _MatchRepository());
    final container = ProviderScope.containerOf(
      tester.element(find.byType(_App)),
    );
    container
        .read(appRouterProvider)
        .push(PostcardRouteLocations.detail('received-old'));
    await tester.pumpAndSettle();
    await _breakSeal(tester);

    String letter() => _letters(tester).single;
    // 번역 중에는 원문을 보여 준다.
    expect(letter(), '先に届いたポストカード');
    expect(find.text('번역하는 중이에요'), findsOneWidget);
    expect(find.text('원문 보기'), findsNothing);

    repository.translationReady = true;
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(letter(), '먼저 받은 엽서');
    expect(find.text('일본어에서 번역됨'), findsOneWidget);
    expect(find.text('번역하는 중이에요'), findsNothing);

    await tester.tap(find.text('원문 보기'));
    await tester.pump();
    expect(letter(), '先に届いたポストカード');
    expect(find.text('원문'), findsOneWidget);
    await tester.tap(find.text('번역 보기'));
    await tester.pump();
    expect(letter(), '먼저 받은 엽서');

    // 대화에서는 받은 엽서에만 번역 줄이 있다.
    container
        .read(appRouterProvider)
        .push(PostcardRouteLocations.thread('match-one'));
    await tester.pumpAndSettle();
    expect(_letters(tester), ['최근에 보낸 엽서', '먼저 받은 엽서']);
    expect(find.text('일본어에서 번역됨'), findsOneWidget);
    expect(find.text('원문 보기'), findsOneWidget);
  });

  testWidgets('번역하지 못한 엽서는 원문과 함께 알리고 바꿔 보기를 두지 않는다', (tester) async {
    final repository = _ArchiveRepository()
      ..translateReceivedOld = true
      ..translationFailed = true;
    await _openApp(tester, repository, _MatchRepository());
    ProviderScope.containerOf(tester.element(find.byType(_App)))
        .read(appRouterProvider)
        .push(PostcardRouteLocations.detail('received-old'));
    await tester.pumpAndSettle();
    await _breakSeal(tester);

    expect(_letters(tester), ['先に届いたポストカード']);
    expect(find.text('번역하지 못해 원문으로 보여 드려요'), findsOneWidget);
    expect(find.text('원문 보기'), findsNothing);
  });

  testWidgets('알림의 엽서를 열어 내 차례에 답장하면 봉한 뒤 온 곳으로 돌아간다', (tester) async {
    final repository = _ArchiveRepository();
    final match = _MatchRepository()..permission = PostcardPermission.canSend;
    final writer = _Writer(repository, match);
    await _openApp(tester, repository, match, writer: writer);
    _push(tester, PostcardRouteLocations.detail('received-old'));
    await tester.pumpAndSettle();
    // 읽기 전에는 답장을 권하지 않는다.
    expect(find.text('답장 쓰기'), findsNothing);
    await _breakSeal(tester);
    expect(_letters(tester), ['먼저 받은 엽서']);
    expect(repository.readIds, ['received-old']);
    expect(repository.receivedCursors, [null]);

    // 쓰지 않고 돌아오면 읽던 편지가 그대로 있다.
    await tester.tap(find.text('답장 쓰기'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('뒤로 가기'));
    await tester.pumpAndSettle();
    expect(_letters(tester), ['먼저 받은 엽서']);

    await tester.tap(find.text('답장 쓰기'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '새로 쓴 답장');
    // 키보드가 아래 버튼을 가리면 위쪽에서 보낸다.
    tester.view.viewInsets = const FakeViewPadding(bottom: 336);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    expect(find.text('이 엽서 보내기').hitTestable(), findsNothing);
    final sendButton = find.text('보내기').hitTestable();
    expect(sendButton, findsOneWidget);
    expect(tester.getCenter(sendButton).dy, lessThan(100));
    expect(
      tester.getRect(find.byType(TextField)).bottom,
      lessThanOrEqualTo(874 - 336),
    );
    await tester.tap(sendButton);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();

    expect(writer.sentTo, ['match-one']);
    expect(find.text('엽서를 건넸어요'), findsOneWidget);
    expect(find.text('이 엽서 보내기'), findsNothing);
    await tester.tap(find.byTooltip('뒤로 가기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // 두 화면이 함께 닫히는 동안 읽던 편지가 스쳐 보이지 않는다.
    expect(_letters(tester), isEmpty);
    await tester.pumpAndSettle();
    // 답장한 편지를 다시 거치지 않고 엽서함으로 돌아온다.
    expect(find.text('답장 쓰기'), findsNothing);
    expect(find.text('새로 쓴 답장'), findsOneWidget);
    expect(repository.receivedCursors, [null, null]);
  });

  testWidgets('엽서함이 답장 전의 매칭을 들고 있어도 새 엽서를 열면 답장할 수 있다', (tester) async {
    final repository = _ArchiveRepository();
    // 엽서함을 볼 때는 아직 상대를 기다리는 중이었다.
    final match = _MatchRepository();
    await _openApp(tester, repository, match);
    await tester.pumpAndSettle();
    match.permission = PostcardPermission.canSend;

    _push(tester, PostcardRouteLocations.detail('received-other'));
    await tester.pumpAndSettle();
    await _breakSeal(tester);
    expect(find.text('상대의 엽서를 기다리고 있어요.'), findsNothing);
    expect(find.text('답장 쓰기'), findsOneWidget);
  });

  testWidgets('매칭을 못 받은 채 연 편지에서 다시 확인하면 답장 버튼이 나온다', (tester) async {
    final repository = _ArchiveRepository();
    final match = _MatchRepository()
      ..permission = PostcardPermission.canSend
      ..isOffline = true;
    await _openApp(tester, repository, match);
    // 엽서함을 받은 뒤 연결이 끊겨, 엽서는 엽서함에 있던 것으로 연다.
    repository
      ..detailError = StateError('연결 끊김')
      ..failMarkRead = true;
    _push(tester, PostcardRouteLocations.detail('received-other'));
    await tester.pumpAndSettle();
    await _breakSeal(tester);
    expect(_letters(tester), ['다른 매칭의 엽서']);
    expect(find.text('답장 쓰기'), findsNothing);

    match.isOffline = false;
    await tester.tap(find.text('답장 가능 여부 다시 확인'));
    await tester.pumpAndSettle();
    expect(find.text('답장 쓰기'), findsOneWidget);
  });

  testWidgets('매칭을 다시 받지 못해도 알고 있던 답장 버튼을 남긴다', (tester) async {
    final match = _MatchRepository()..permission = PostcardPermission.canSend;
    await _openApp(tester, _ArchiveRepository(), match);
    _push(tester, PostcardRouteLocations.detail('received-other'));
    await tester.pumpAndSettle();
    await _breakSeal(tester);

    match.isOffline = true;
    _resume(tester);
    await tester.pumpAndSettle();
    expect(find.text('답장 쓰기'), findsOneWidget);
    expect(find.text('답장 가능 여부 다시 확인'), findsNothing);
  });

  testWidgets('엽서함에 있던 엽서로 연 편지는 연결이 끊긴 채 다시 확인해도 남는다', (tester) async {
    final repository = _ArchiveRepository();
    final match = _MatchRepository()..isOffline = true;
    await _openApp(tester, repository, match);
    repository
      ..isOffline = true
      ..detailError = StateError('연결 끊김')
      ..failMarkRead = true;
    _push(tester, PostcardRouteLocations.detail('received-other'));
    await tester.pumpAndSettle();
    await _breakSeal(tester);
    expect(_letters(tester), ['다른 매칭의 엽서']);

    _resume(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('답장 가능 여부 다시 확인'));
    await tester.pumpAndSettle();
    expect(_letters(tester), ['다른 매칭의 엽서']);
  });

  testWidgets('번역이 오래 걸리면 다시 확인할 수 있고, 누르면 도착한 번역을 보여 준다', (tester) async {
    final repository = _ArchiveRepository()..translateReceivedOld = true;
    await _openApp(tester, repository, _MatchRepository());
    _push(tester, PostcardRouteLocations.detail('received-old'));
    await tester.pumpAndSettle();
    // 봉투를 오래 보고 있어도, 봉인을 떼면 처음부터 다시 확인한다.
    await tester.pump(const Duration(seconds: 60));
    await _breakSeal(tester);
    expect(find.text('번역하는 중이에요'), findsOneWidget);
    expect(find.text('다시 확인하기'), findsNothing);
    for (var second = 0; second < 80; second++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text('다시 확인하기'), findsOneWidget);

    repository.translationReady = true;
    await tester.tap(find.text('다시 확인하기'));
    await tester.pump();
    expect(find.text('다시 확인하기'), findsNothing);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(_letters(tester), ['먼저 받은 엽서']);
    expect(find.text('일본어에서 번역됨'), findsOneWidget);
  });

  testWidgets('대화의 답장 버튼은 매칭을 다시 받는 동안에도 그 자리에 있다', (tester) async {
    final repository = _ArchiveRepository()..readIds.add('received-old');
    final match = _MatchRepository()..permission = PostcardPermission.canSend;
    final writer = _Writer(repository, match);
    await _openApp(tester, repository, match, writer: writer);
    _push(tester, PostcardRouteLocations.thread('match-one'));
    await tester.pumpAndSettle();
    final reply = find.text('답장 쓰기').hitTestable();
    final place = tester.getRect(reply);

    match.delay = const Duration(seconds: 2);
    _resume(tester);
    for (var step = 0; step < 6; step++) {
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.getRect(reply), place);
    }
    await tester.pumpAndSettle();

    // 답장한 뒤에는 상대 차례인 것을 받기 전에도 다시 권하지 않는다.
    await tester.tap(reply);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '새로 쓴 답장');
    await tester.pump();
    match.delay = const Duration(seconds: 20);
    await tester.tap(find.text('이 엽서 보내기'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byTooltip('뒤로 가기'));
    for (var step = 0; step < 50; step++) {
      await tester.pump(const Duration(milliseconds: 500));
      expect(reply, findsNothing);
    }
    await tester.pumpAndSettle();
    expect(find.text('상대의 엽서를 기다리고 있어요.'), findsOneWidget);
  });

  testWidgets('대화에서 답장하면 보낸 엽서가 맨 위에 놓인다', (tester) async {
    final repository = _ArchiveRepository()..readIds.add('received-old');
    final match = _MatchRepository()..permission = PostcardPermission.canSend;
    final writer = _Writer(repository, match);
    await _openApp(tester, repository, match, writer: writer);
    _push(tester, PostcardRouteLocations.thread('match-one'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('답장 쓰기'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '새로 쓴 답장');
    await tester.pump();
    await tester.tap(find.text('이 엽서 보내기'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('뒤로 가기'));
    await tester.pumpAndSettle();

    expect(find.text('주고받은 엽서'), findsOneWidget);
    expect(_letters(tester).first, '새로 쓴 답장');
    _expectNewestFirst(tester, ['reply', 'sent-latest']);
    expect(find.text('답장 쓰기'), findsNothing);
    expect(repository.conversations, ['match-one', 'match-one']);
  });

  for (final (size, textScale) in [
    (const Size(320, 568), 1.0),
    (const Size(375, 667), 1.0),
    (const Size(402, 874), 2.0),
    (const Size(320, 568), 2.0),
    (const Size(820, 1180), 1.0),
  ]) {
    testWidgets('$size, 글씨 $textScale배에서 200자 편지를 끝까지 읽는다', (tester) async {
      final repository = _ArchiveRepository()
        ..longLetter = true
        ..readIds.add('received-old');
      final match = _MatchRepository()..permission = PostcardPermission.canSend;
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _openApp(tester, repository, match, size: size);
      _push(tester, PostcardRouteLocations.detail('received-old'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final reply = tester.getRect(find.text('답장 쓰기'));

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -4000),
      );
      await tester.pumpAndSettle();
      // 마지막 줄이 봉투와 버튼에 가리지 않는다.
      final letter = tester.getRect(find.byType(SelectableText));
      expect(letter.bottom, lessThan(reply.top - 40));
      expect(letter.bottom, greaterThan(0));

      _push(tester, PostcardRouteLocations.thread('match-one'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}

final _seal = find.bySemanticsLabel('봉인을 뜯어 엽서 열기');
final _threadScroll = find
    .descendant(
      of: find.byType(CustomScrollView),
      matching: find.byType(Scrollable),
    )
    .first;

/// 봉투의 봉인을 떼고 편지지가 다 펼쳐질 때까지 기다린다.
Future<void> _breakSeal(WidgetTester tester) async {
  await tester.tap(_seal);
  await tester.pumpAndSettle();
}

/// 화면에 펼쳐진 편지의 글.
List<String> _letters(WidgetTester tester) => [
  for (final text in tester.widgetList<SelectableText>(
    find.descendant(
      of: find.byType(PostcardMessageText),
      matching: find.byType(SelectableText),
    ),
  ))
    text.data!,
];

Future<void> _openApp(
  WidgetTester tester,
  _ArchiveRepository repository,
  _MatchRepository match, {
  _Writer? writer,
  _SafetyRepository? safety,
  Size size = const Size(402, 874),
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appInitialLocationProvider.overrideWithValue(AppRoutes.postcards),
        postcardRepositoryProvider.overrideWithValue(repository),
        matchRepositoryProvider.overrideWithValue(match),
        if (safety != null) safetyRepositoryProvider.overrideWithValue(safety),
        if (writer != null)
          compose.postcardRepositoryProvider.overrideWithValue(writer),
      ],
      child: const _App(),
    ),
  );
  await tester.pumpAndSettle();
}

/// 다른 앱에 다녀온다.
void _resume(WidgetTester tester) => tester.binding
  ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
  ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);

void _push(WidgetTester tester, String location) {
  ProviderScope.containerOf(tester.element(find.byType(_App)))
      .read(appRouterProvider)
      .push(location);
}

/// 엽서가 위에서 아래로 주어진 순서(최신순)로 놓였는지 본다.
void _expectNewestFirst(WidgetTester tester, List<String> ids) {
  final tops = [
    for (final id in ids) tester.getTopLeft(find.byKey(ValueKey(id))).dy,
  ];
  for (var index = 1; index < tops.length; index++) {
    expect(tops[index], greaterThan(tops[index - 1]), reason: ids[index]);
  }
}

class _App extends ConsumerWidget {
  const _App();

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      MaterialApp.router(routerConfig: ref.watch(appRouterProvider));
}

class _ArchiveRepository implements PostcardRepository {
  final readIds = <String>[];
  final receivedCursors = <String?>[];
  final conversations = <String>[];
  bool failNextPage = false;
  bool empty = false;
  bool failConversation = false;
  bool isOffline = false;
  Object? detailError;
  int archiveRequests = 0;
  Postcard? reply;
  int extraSentCount = 0;
  bool failMarkRead = false;
  bool longLetter = false;
  // received-old를 일본어 사용자가 쓴 엽서로 두고 번역 상태를 바꿔 본다.
  bool translateReceivedOld = false;
  bool translationReady = false;
  bool translationFailed = false;
  static const thumbnail = 'https://example.com/photo.jpg';

  @override
  Future<PostcardPage> list(
    PostcardFolder folder, {
    String? cursor,
    String? matchId,
  }) async {
    if (matchId == null && folder == PostcardFolder.received) archiveRequests++;
    if (isOffline) throw StateError('연결 끊김');
    if (matchId != null && failConversation) throw StateError('대화 조회 실패');
    if (empty) return const PostcardPage(items: []);
    if (folder == PostcardFolder.received) {
      if (matchId != null) {
        conversations.add(matchId);
        return PostcardPage(
          items: [
            await detail(
              matchId == 'match-two' ? 'received-other' : 'received-old',
            ),
          ],
        );
      }
      receivedCursors.add(cursor);
      if (cursor != null && failNextPage) {
        failNextPage = false;
        throw StateError('다음 페이지 실패');
      }
      return cursor == null
          ? PostcardPage(
              items: [await detail('received-other')],
              nextCursor: 'next',
            )
          : PostcardPage(items: [await detail('received-old')]);
    }
    return PostcardPage(
      items: [
        ?reply,
        await detail('sent-latest'),
        for (var index = 0; index < extraSentCount; index++)
          Postcard(
            id: 'sent-extra-$index',
            matchId: 'match-one',
            sender: '나',
            receiver: '산책',
            content: '추가 엽서',
            isRead: true,
            sentAt: DateTime(2026, 12, 1, 0, index),
            thumbnailUrl: thumbnail,
          ),
      ],
    );
  }

  @override
  Future<Postcard> detail(String id) async {
    if (detailError case final error?) throw error;
    final (matchId, sender, receiver, message, hour) = switch (id) {
      'received-old' => ('match-one', '산책', '나', '먼저 받은 엽서', 9),
      'received-other' => ('match-two', '바람', '나', '다른 매칭의 엽서', 10),
      'sent-latest' => ('match-one', '나', '산책', '최근에 보낸 엽서', 11),
      _ => throw StateError('Unknown postcard ID'),
    };
    final translated = translateReceivedOld && id == 'received-old';
    return Postcard(
      id: id,
      matchId: matchId,
      sender: sender,
      receiver: receiver,
      content: translated
          ? '先に届いたポストカード'
          : longLetter
          ? '나눠 준 순간을 오래 봤어요. ' * 11
          : message,
      isRead: readIds.contains(id),
      sentAt: DateTime(2026, 11, 30, hour),
      thumbnailUrl: thumbnail,
      sourceLanguage: translated ? 'ja' : null,
      translatedContent: translated && translationReady ? message : null,
      translationStatus: !translated
          ? PostcardTranslationStatus.notNeeded
          : translationFailed
          ? PostcardTranslationStatus.failed
          : translationReady
          ? PostcardTranslationStatus.completed
          : PostcardTranslationStatus.pending,
    );
  }

  @override
  Future<Postcard> markRead(String id) async {
    if (failMarkRead) throw StateError('읽음 처리 실패');
    readIds.add(id);
    return detail(id);
  }
}

class _MatchRepository implements MatchRepository {
  PostcardPermission permission = PostcardPermission.waitingForReply;
  bool isOffline = false;
  Duration? delay;

  /// 있으면 상대 정보가 온 것으로 본다.
  String? partnerId;

  @override
  Future<MatchDetail> getMatchDetail(String matchId) async {
    if (isOffline) throw StateError('연결 끊김');
    final permission = this.permission;
    if (delay case final delay?) await Future<void>.delayed(delay);
    final preview = MatchDetail.preview(
      id: matchId,
      myPhotoId: 'mine',
      myImageUrl: _ArchiveRepository.thumbnail,
      partnerImageUrl: _ArchiveRepository.thumbnail,
      matchedAt: DateTime(2026, 11, 29),
      explanation: '',
      postcardPermission: permission,
    );
    final partnerId = this.partnerId;
    if (partnerId == null) return preview;
    return MatchDetail(
      matchId: matchId,
      myPhoto: preview.myPhoto,
      partnerPhoto: preview.partnerPhoto,
      partner: MatchPartner(
        id: partnerId,
        nickname: '산책',
        profileImageUrl: null,
      ),
      postcardPermission: permission,
    );
  }
}

class _Writer implements compose_repository.PostcardRepository {
  _Writer(this.archive, this.matches);

  final _ArchiveRepository archive;
  final _MatchRepository matches;
  final sentTo = <String>[];

  @override
  Future<sent.Postcard> sendPostcard({
    required String matchId,
    required String content,
    required String idempotencyKey,
  }) async {
    sentTo.add(matchId);
    matches.permission = PostcardPermission.waitingForReply;
    final sentAt = DateTime(2026, 11, 30, 12);
    archive.reply = Postcard(
      id: 'reply',
      matchId: matchId,
      sender: '나',
      receiver: '산책',
      content: content,
      isRead: false,
      sentAt: sentAt,
      thumbnailUrl: _ArchiveRepository.thumbnail,
    );
    return sent.Postcard(
      id: 'reply',
      matchId: matchId,
      sender: const sent.PostcardUser(
        id: 'me',
        nickname: '나',
        profileImageUrl: null,
      ),
      receiver: const sent.PostcardUser(
        id: 'partner',
        nickname: '산책',
        profileImageUrl: null,
      ),
      content: content,
      isRead: false,
      readAt: null,
      sentAt: sentAt,
      momentThumbnailUrl: _ArchiveRepository.thumbnail,
    );
  }
}

class _SafetyRepository implements SafetyRepository {
  String? targetId;

  final blockedIds = <String>[];
  Object? blockError;
  VoidCallback? onBlock;

  @override
  Future<void> blockUser(String userId) async {
    if (blockError case final error?) throw error;
    blockedIds.add(userId);
    onBlock?.call();
  }

  @override
  Future<Report> report({
    required ReportTargetType targetType,
    required String targetId,
    required String reasonCode,
    String? detail,
  }) async {
    this.targetId = targetId;
    return Report(
      id: 'report-1',
      targetType: targetType.apiValue,
      targetId: targetId,
      reasonCode: reasonCode,
      status: 'PENDING',
      createdAt: DateTime.utc(2026, 12, 8),
    );
  }
}
