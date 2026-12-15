import 'package:dalm/core/widgets/dalm_photo_pair.dart';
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
import 'package:dalm/features/postcard/presentation/widgets/postcard_envelope.dart';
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
    expect(repository.readIds, ['received-other']);
    expect(find.text('다른 매칭의 엽서'), findsOneWidget);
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
    // 엽서 쓰기 화면과 같은 크기다(postcard_write_screen_test).
    final photoFrames = find.descendant(
      of: find.byType(DalmPhotoPair),
      matching: find.byType(AspectRatio),
    );
    for (final frame in [photoFrames.first, photoFrames.last]) {
      expect(tester.getSize(frame).width, closeTo(155, 0.01));
      expect(tester.getSize(frame).height, closeTo(155 * 4 / 3, 0.01));
    }
    expect(repository.readIds, isEmpty);
    final received = find.byKey(const ValueKey('received-old'));
    final sent = find.byKey(const ValueKey('sent-latest'));
    expect(
      tester.getTopLeft(find.text('최근 엽서부터')).dy,
      lessThan(tester.getTopLeft(sent).dy),
    );
    expect(
      tester.getTopLeft(sent).dy,
      lessThan(tester.getTopLeft(received).dy),
    );
    expect(find.byType(SelectableText), findsNothing);

    final receivedLabel = find.descendant(
      of: received,
      matching: find.text('받은 엽서'),
    );
    final photoPair = find.byType(DalmPhotoPair);
    final beforeOpen = tester.widget<DalmPhotoPair>(photoPair);
    final closedY = tester.getTopLeft(receivedLabel).dy;
    await tester.tap(
      find.descendant(of: received, matching: find.text('엽서 열기')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 70));
    expect(find.byType(SelectableText), findsNothing);
    await tester.pump(const Duration(milliseconds: 130));
    final openingY = tester.getTopLeft(receivedLabel).dy;
    expect(openingY, greaterThan(closedY));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(receivedLabel).dy, greaterThan(openingY));
    expect(
      tester.getTopLeft(find.byType(SelectableText)).dy,
      lessThan(tester.getTopLeft(receivedLabel).dy),
    );
    final afterOpen = tester.widget<DalmPhotoPair>(photoPair);
    expect(afterOpen.leftImage, same(beforeOpen.leftImage));
    expect(afterOpen.rightImage, same(beforeOpen.rightImage));
    expect(find.byTooltip('더보기'), findsOneWidget);
    final envelope = tester.getRect(
      find.descendant(of: received, matching: find.byType(InkWell)),
    );
    final letter = tester.getRect(
      find.descendant(of: received, matching: find.byType(DecoratedBox)).first,
    );
    expect(letter.left, closeTo(envelope.left + 10, 0.01));
    expect(letter.right, closeTo(envelope.right - 10, 0.01));
    expect(letter.height, lessThan(envelope.height));
    expect(
      tester.widget<SelectableText>(find.byType(SelectableText)).data,
      '먼저 받은 엽서',
    );

    await tester.tap(find.byTooltip('더보기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('이 엽서 신고'));
    await tester.pumpAndSettle();
    expect(find.text('엽서 신고'), findsOneWidget);
    expect(find.text('불쾌하거나 부적절한 엽서'), findsOneWidget);
    await tester.tap(find.byTooltip('뒤로 가기'));
    await tester.pumpAndSettle();

    final openSent = find.descendant(of: sent, matching: find.text('엽서 열기'));
    await tester.ensureVisible(openSent);
    await tester.pumpAndSettle();
    await tester.tap(openSent);
    await tester.pumpAndSettle();
    expect(
      tester.widget<SelectableText>(find.byType(SelectableText)).data,
      '최근에 보낸 엽서',
    );

    expect(find.byTooltip('더보기'), findsNothing);
    await tester.tap(find.descendant(of: sent, matching: find.text('닫기')));
    await tester.pumpAndSettle();
    expect(find.byType(SelectableText), findsNothing);
    expect(repository.readIds, ['received-old']);
    expect(find.text('답장 쓰기'), findsNothing);
    expect(find.text('상대의 엽서를 기다리고 있어요.'), findsOneWidget);

    await tester.tap(find.byTooltip('뒤로 가기'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.circle), findsNothing);
    expect(find.textContaining('새 엽서 도착'), findsOneWidget);
  });

  testWidgets('긴 대화의 오래된 알림 대상도 최신순 제자리에서 펼쳐 보여주고 읽음 처리한다', (tester) async {
    final repository = _ArchiveRepository()..extraSentCount = 35;
    await _openApp(tester, repository, _MatchRepository());
    _push(tester, PostcardRouteLocations.detail('received-old'));
    await tester.pumpAndSettle();

    // 보낸 엽서 35장(12월 1일)이 더 최근이라, 11월 30일에 받은 대상은 맨 아래에 남는다.
    _expectNewestFirst(tester, [
      for (var index = 34; index >= 0; index--) 'sent-extra-$index',
      'sent-latest',
      'received-old',
    ]);
    // 맨 아래 대상이 실제로 만들어지고, 그 자리로 스크롤돼 눌 수 있게 보인다.
    expect(
      find.byKey(const ValueKey('received-old')).hitTestable(),
      findsOneWidget,
    );
    expect(_expandedIds(tester), ['received-old']);
    expect(repository.readIds, ['received-old']);
    expect(repository.receivedCursors, [null]);
    expect(repository.conversations, ['match-one']);
  });

  testWidgets('나 → 상대 → 나 대화에서 상대 엽서 알림으로 들어와도 순서를 바꾸지 않는다', (tester) async {
    final repository = _ArchiveRepository()
      ..firstSent = Postcard(
        id: 'sent-first',
        matchId: 'match-one',
        sender: '나',
        receiver: '산책',
        content: '처음 보낸 엽서',
        isRead: true,
        sentAt: DateTime(2026, 11, 30, 8),
        thumbnailUrl: _ArchiveRepository.thumbnail,
      );
    await _openApp(tester, repository, _MatchRepository());
    _push(tester, PostcardRouteLocations.detail('received-old'));
    await tester.pumpAndSettle();

    _expectNewestFirst(tester, ['sent-latest', 'received-old', 'sent-first']);
    expect(find.text('최근 엽서부터'), findsOneWidget);
    expect(_expandedIds(tester), ['received-old']);
    expect(
      find.byKey(const ValueKey('received-old')).hitTestable(),
      findsOneWidget,
    );
    expect(repository.readIds, ['received-old']);
  });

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
    final received = find.byKey(const ValueKey('received-old'));
    await tester.tap(
      find.descendant(of: received, matching: find.text('엽서 열기')),
    );
    await tester.pumpAndSettle();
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
    expect(find.text('주고받은 엽서'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('엽서함'), findsWidgets);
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

    String letter() =>
        tester.widget<SelectableText>(find.byType(SelectableText)).data!;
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

    // 보낸 엽서에는 번역 줄이 없다.
    final sentEnvelope = find.descendant(
      of: find.byKey(const ValueKey('sent-latest')),
      matching: find.text('엽서 열기'),
    );
    await tester.ensureVisible(sentEnvelope);
    await tester.pumpAndSettle();
    await tester.tap(sentEnvelope);
    await tester.pumpAndSettle();
    expect(find.text('일본어에서 번역됨'), findsNothing);
    expect(find.text('원문 보기'), findsNothing);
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

    expect(
      tester.widget<SelectableText>(find.byType(SelectableText)).data,
      '先に届いたポストカード',
    );
    expect(find.text('번역하지 못해 원문으로 보여 드려요'), findsOneWidget);
    expect(find.text('원문 보기'), findsNothing);
  });

  testWidgets('알림의 엽서 ID에서 같은 매칭 상세를 열고 내 차례에만 답장한다', (tester) async {
    final repository = _ArchiveRepository();
    final match = _MatchRepository()..permission = PostcardPermission.canSend;
    final writer = _Writer(repository, match);
    await _openApp(tester, repository, match, writer: writer);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(_App)),
    );
    container
        .read(appRouterProvider)
        .push(PostcardRouteLocations.detail('received-old'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<SelectableText>(find.byType(SelectableText)).data,
      '먼저 받은 엽서',
    );
    expect(repository.readIds, ['received-old']);
    expect(
      find.byKey(const ValueKey('received-old')).hitTestable(),
      findsOneWidget,
    );
    expect(repository.receivedCursors, [null]);
    expect(find.text('답장 쓰기'), findsOneWidget);

    await tester.tap(find.text('답장 쓰기'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '새로 쓴 답장');
    final sendButton = find.text('이 엽서 보내기');
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    expect(sendButton.hitTestable(), findsOneWidget);
    final actionPosition = tester.getTopLeft(sendButton);
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -180),
    );
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(sendButton), actionPosition);
    await tester.tap(sendButton);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();

    expect(writer.sentTo, ['match-one']);
    expect(find.text('주고받은 엽서'), findsOneWidget);
    expect(find.text('답장 쓰기'), findsNothing);
    final reply = find.byKey(const ValueKey('reply'));
    expect(
      tester.getTopLeft(reply).dy,
      lessThan(tester.getTopLeft(find.byKey(const ValueKey('sent-latest'))).dy),
    );
    final replyEnvelope = find.descendant(
      of: reply,
      matching: find.text('엽서 열기'),
    );
    await tester.ensureVisible(replyEnvelope);
    await tester.pumpAndSettle();
    await tester.tap(replyEnvelope);
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (widget) => widget is SelectableText && widget.data == '새로 쓴 답장',
      ),
      findsOneWidget,
    );
    expect(repository.receivedCursors, [null]);
    expect(repository.conversations, ['match-one', 'match-one']);
    await tester.tap(find.byTooltip('뒤로 가기'));
    await tester.pumpAndSettle();
    expect(find.text('새로 쓴 답장'), findsOneWidget);
    expect(repository.receivedCursors, [null, null]);
  });
}

Future<void> _openApp(
  WidgetTester tester,
  _ArchiveRepository repository,
  _MatchRepository match, {
  _Writer? writer,
  _SafetyRepository? safety,
}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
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

void _push(WidgetTester tester, String location) {
  ProviderScope.containerOf(tester.element(find.byType(_App)))
      .read(appRouterProvider)
      .push(location);
}

/// 엽서가 위에서 아래로 주어진 순서(최신순)로 놓였는지 본다.
void _expectNewestFirst(WidgetTester tester, List<String> ids) {
  final envelopes = tester
      .widgetList<PostcardEnvelope>(find.byType(PostcardEnvelope))
      .map((envelope) => envelope.message.postcard.id)
      .toList();
  expect(envelopes, ids);
  final tops = [
    for (final id in ids) tester.getTopLeft(find.byKey(ValueKey(id))).dy,
  ];
  for (var index = 1; index < tops.length; index++) {
    expect(tops[index], greaterThan(tops[index - 1]), reason: ids[index]);
  }
}

List<String> _expandedIds(WidgetTester tester) => [
  for (final envelope in tester.widgetList<PostcardEnvelope>(
    find.byType(PostcardEnvelope),
  ))
    if (envelope.expanded) envelope.message.postcard.id,
];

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
  Postcard? reply;
  int extraSentCount = 0;
  Postcard? firstSent;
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
        ?firstSent,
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
      content: translated ? '先に届いたポストカード' : message,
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
    readIds.add(id);
    return detail(id);
  }
}

class _MatchRepository implements MatchRepository {
  PostcardPermission permission = PostcardPermission.waitingForReply;

  @override
  Future<MatchDetail> getMatchDetail(String matchId) async =>
      MatchDetail.preview(
        id: matchId,
        myPhotoId: 'mine',
        myImageUrl: _ArchiveRepository.thumbnail,
        partnerImageUrl: _ArchiveRepository.thumbnail,
        matchedAt: DateTime(2026, 11, 29),
        explanation: '',
        postcardPermission: permission,
      );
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

  @override
  Future<void> blockUser(String userId) async {}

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
