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
    expect(find.text('답장할 차례 1'), findsOneWidget);
    expect(find.text('답장을 기다리는 중 1'), findsOneWidget);
    expect(find.text('다른 매칭의 엽서'), findsOneWidget);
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
    expect(find.text('이 엽서 신고'), findsOneWidget);
    final envelope = tester.getRect(
      find.descendant(of: received, matching: find.byType(InkWell)),
    );
    final letter = tester.getRect(
      find.descendant(of: received, matching: find.byType(DecoratedBox)).first,
    );
    expect(letter.left, closeTo(envelope.left + 4, 0.01));
    expect(letter.right, closeTo(envelope.right - 4, 0.01));
    expect(letter.height, lessThan(envelope.height));
    expect(
      tester.widget<SelectableText>(find.byType(SelectableText)).data,
      '먼저 받은 엽서',
    );

    final reportButton = find.text('이 엽서 신고');
    await tester.ensureVisible(reportButton);
    await tester.tap(reportButton);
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

    expect(find.text('이 엽서 신고'), findsNothing);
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

  testWidgets('긴 대화의 오래된 알림 대상은 먼저 보이고 읽음 처리한다', (tester) async {
    final repository = _ArchiveRepository()..extraSentCount = 35;
    await _openApp(tester, repository, _MatchRepository());
    final container = ProviderScope.containerOf(
      tester.element(find.byType(_App)),
    );
    container
        .read(appRouterProvider)
        .push(PostcardRouteLocations.detail('received-old'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('received-old')).hitTestable(),
      findsOneWidget,
    );
    expect(find.text('먼저 받은 엽서'), findsOneWidget);
    expect(repository.readIds, ['received-old']);
    expect(repository.receivedCursors, [null]);
    expect(repository.conversations, ['match-one']);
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
    final reportButton = find.text('이 엽서 신고');
    await tester.ensureVisible(reportButton);
    await tester.tap(reportButton);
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
  Postcard? reply;
  int extraSentCount = 0;
  static const thumbnail = 'https://example.com/photo.jpg';

  @override
  Future<PostcardPage> list(
    PostcardFolder folder, {
    String? cursor,
    String? matchId,
  }) async {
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
    final (matchId, sender, receiver, message, hour) = switch (id) {
      'received-old' => ('match-one', '산책', '나', '먼저 받은 엽서', 9),
      'received-other' => ('match-two', '바람', '나', '다른 매칭의 엽서', 10),
      'sent-latest' => ('match-one', '나', '산책', '최근에 보낸 엽서', 11),
      _ => throw StateError('Unknown postcard ID'),
    };
    return Postcard(
      id: id,
      matchId: matchId,
      sender: sender,
      receiver: receiver,
      content: message,
      isRead: readIds.contains(id),
      sentAt: DateTime(2026, 11, 30, hour),
      thumbnailUrl: thumbnail,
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
