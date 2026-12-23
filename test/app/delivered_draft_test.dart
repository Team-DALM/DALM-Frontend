import 'dart:async';

import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/features/match/domain/entities/match_detail.dart';
import 'package:dalm/features/match/presentation/routes/match_routes.dart';
import 'package:dalm/features/postcard/data/postcard_draft_preferences.dart';
import 'package:dalm/features/postcard/data/providers/postcard_data_providers.dart';
import 'package:dalm/features/postcard/domain/entities/postcard.dart';
import 'package:dalm/features/postcard/domain/postcard_repository.dart'
    show PostcardFolder, PostcardPage;
import 'package:dalm/features/postcard/domain/repositories/postcard_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes/app_rig.dart';

/// 보낸 뒤 응답만 받지 못하면, 앱은 엽서가 전해졌는지 모른 채 초안을 남긴다.
/// 다시 열었을 때 전해진 글은 치우고, 전해지지 않은 글은 지우지 않아야 한다.
void main() {
  late _Server server;
  late AppRig rig;

  Future<void> start(WidgetTester tester, {_SlowPostcards? postcards}) async {
    server = _Server(() => rig);
    rig = await pumpAppRig(
      tester,
      AppRoutes.home,
      postcards: postcards,
      overrides: [postcardRepositoryProvider.overrideWithValue(server)],
    );
    unawaited(rig.router.push(MatchRouteLocations.detail('match-1')));
    await settle(tester);
  }

  Future<void> openComposer(WidgetTester tester) async {
    unawaited(rig.router.push(MatchRouteLocations.postcardWrite('match-1')));
    await settle(tester);
  }

  Future<void> closeComposer(WidgetTester tester) async {
    rig.router.pop();
    await settle(tester);
  }

  Future<void> send(WidgetTester tester, [String? text]) async {
    if (text != null) {
      await tester.enterText(find.byType(TextField), text);
      await tester.pump();
    }
    await tester.tap(find.text('이 엽서 보내기'));
    await settle(tester, 500);
  }

  String written(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField)).controller!.text;

  testWidgets('전해진 글은 답장이 온 뒤 다음 답장 칸에 남지 않는다', (tester) async {
    await start(tester);
    await openComposer(tester);
    server.failure = _timeout;
    await send(tester, '첫 엽서');
    expect(find.text('응답 시간 초과'), findsOneWidget);
    await closeComposer(tester);

    server.partnerReplies();
    await openComposer(tester);

    expect(written(tester), isEmpty);
  });

  testWidgets('매칭을 한 번 받지 못해 다시 시도해도 전해진 글은 남지 않는다', (tester) async {
    await start(tester);
    await openComposer(tester);
    server.failure = _timeout;
    await send(tester, '첫 엽서');
    await closeComposer(tester);

    server.partnerReplies();
    rig.matches.failOnce = _offline;
    await openComposer(tester);
    await tester.tap(find.text('다시 시도'));
    await settle(tester);

    expect(written(tester), isEmpty);
  });

  testWidgets('답장 전에 다시 열면 글이 그대로 있고, 다시 보내면 보낸 것으로 끝난다', (tester) async {
    await start(tester);
    await openComposer(tester);
    server.failure = _timeout;
    await send(tester, '첫 엽서');
    await closeComposer(tester);

    server.failure = null;
    await openComposer(tester);
    expect(written(tester), '첫 엽서');
    await send(tester);
    await settle(tester, 4000);

    expect(rig.postcards.sent, hasLength(1));
    expect(find.byType(SnackBar), findsNothing);
    expect(find.text('엽서를 건넸어요'), findsOneWidget);
    await closeComposer(tester);
    expect(rig.stack.last, MatchRouteLocations.detail('match-1'));
  });

  testWidgets('전해지지 않은 글은 쓰던 글로 남는다', (tester) async {
    await start(tester);
    await openComposer(tester);
    server.failure = _offline;
    await send(tester, '첫 엽서');
    await closeComposer(tester);

    await openComposer(tester);

    expect(written(tester), '첫 엽서');
  });

  testWidgets('조금 전에 보낸 것과 같은 말이어도 보내지 못한 글은 남는다', (tester) async {
    await start(tester);
    final now = DateTime.now();
    rig.postcards.sent.add(
      rigPostcard(
        'sent-1',
        '고마워요',
        now.toUtc().subtract(const Duration(minutes: 2)),
        mine: true,
      ),
    );
    await PostcardDraftPreferences.save(
      'match-1',
      '고마워요',
      attempt: (content: '고마워요', key: 'second', at: now),
    );

    await openComposer(tester);

    expect(written(tester), '고마워요');
  });

  testWidgets('전해졌는지 확인하는 동안 보내기를 누르면 보내는 글을 지우지 않는다', (tester) async {
    final postcards = _SlowPostcards();
    await start(tester, postcards: postcards);
    final at = DateTime.now().subtract(const Duration(hours: 1));
    postcards.sent.add(
      rigPostcard('sent-1', '좋은 하루 보내세요', at.toUtc(), mine: true),
    );
    await PostcardDraftPreferences.save(
      'match-1',
      '좋은 하루 보내세요',
      attempt: (content: '좋은 하루 보내세요', key: 'first', at: at),
    );
    await openComposer(tester);

    server
      ..failure = _offline
      ..gate = Completer();
    await send(tester);
    postcards.gate.complete();
    await settle(tester, 300);
    server.gate!.complete();
    await settle(tester, 500);

    expect(find.text('연결 안 됨'), findsOneWidget);
    expect(written(tester), '좋은 하루 보내세요');
  });
}

const _timeout = NetworkException(
  type: NetworkExceptionType.receiveTimeout,
  message: '응답 시간 초과',
);
const _offline = NetworkException(
  type: NetworkExceptionType.connection,
  message: '연결 안 됨',
);

/// 실제 서버처럼, 같은 키로 온 요청에는 저장한 엽서를 돌려주고 내 차례가 아니면
/// 받지 않는다. 시간 초과는 저장한 뒤에, 연결 오류는 저장하기 전에 난다.
class _Server implements PostcardRepository {
  _Server(this._rig);

  final AppRig Function() _rig;
  final _byKey = <String, Postcard>{};
  NetworkException? failure;
  Completer<void>? gate;

  void partnerReplies() {
    final rig = _rig();
    rig.postcards.received.add(
      rigPostcard('received-2', '반가워요', DateTime.now().toUtc()),
    );
    rig.matches.permission = PostcardPermission.canSend;
  }

  @override
  Future<Postcard> sendPostcard({
    required String matchId,
    required String content,
    required String idempotencyKey,
  }) async {
    await gate?.future;
    if (failure == _offline) throw _offline;
    if (_byKey[idempotencyKey] case final stored?) return stored;
    final rig = _rig();
    if (rig.matches.permission != PostcardPermission.canSend) {
      throw const NetworkException(
        type: NetworkExceptionType.badResponse,
        statusCode: 409,
        code: 'POSTCARD_REPLY_NOT_RECEIVED',
        message: '아직 보낼 수 없어요.',
      );
    }

    final now = DateTime.now().toUtc();
    final id = 'sent-${_byKey.length + 1}';
    rig.matches.permission = PostcardPermission.waitingForReply;
    rig.postcards.sent.add(rigPostcard(id, content, now, mine: true));
    final stored = _byKey[idempotencyKey] = Postcard(
      id: id,
      matchId: matchId,
      sender: const PostcardUser(
        id: 'me',
        nickname: '나',
        profileImageUrl: null,
      ),
      receiver: const PostcardUser(
        id: 'partner-1',
        nickname: '산책',
        profileImageUrl: null,
      ),
      content: content,
      readAt: null,
      sentAt: now,
      momentThumbnailUrl: 'https://example.com/a.jpg',
      isRead: false,
    );
    if (failure case final failure?) throw failure;
    return stored;
  }
}

/// 보낸 엽서 목록이 [gate]를 끝낼 때까지 오지 않는다.
class _SlowPostcards extends RigPostcardRepository {
  final gate = Completer<void>();

  @override
  Future<PostcardPage> list(
    PostcardFolder folder, {
    String? cursor,
    String? matchId,
  }) async {
    if (folder == PostcardFolder.sent) await gate.future;
    return super.list(folder, cursor: cursor, matchId: matchId);
  }
}
