import 'dart:async';

import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/features/match/data/providers/match_data_providers.dart';
import 'package:dalm/features/match/domain/entities/match_detail.dart';
import 'package:dalm/features/match/domain/repositories/match_repository.dart';
import 'package:dalm/features/postcard/data/postcard_draft_preferences.dart';
import 'package:dalm/features/postcard/data/providers/postcard_data_providers.dart';
import 'package:dalm/features/postcard/domain/entities/postcard.dart';
import 'package:dalm/features/postcard/domain/repositories/postcard_repository.dart';
import 'package:dalm/features/postcard/presentation/views/postcard_write_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('입력을 멈추면 초안을 저장하고 다시 열면 그 글과 글자 수가 보인다', (tester) async {
    final app = _TestApp();
    await app.open(tester);
    await tester.enterText(find.byType(TextField), '쓰다 만 엽서');
    await tester.pump(const Duration(milliseconds: 100));
    expect(await _draft(tester), isNull);
    await tester.pump(const Duration(milliseconds: 500));
    expect(await _draft(tester), '쓰다 만 엽서');

    await app.leave(tester);
    await app.write(tester);

    expect(_text(tester), '쓰다 만 엽서');
    expect(find.text('7 / 200'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('다 저장되기 전에 뒤로 가도 글이 남고, 모두 지우면 초안도 지운다', (tester) async {
    final app = _TestApp();
    await app.open(tester);
    await tester.enterText(find.byType(TextField), '쓰다 만 엽서');
    await app.leave(tester);
    expect(await _draft(tester), '쓰다 만 엽서');

    await app.write(tester);
    await tester.enterText(find.byType(TextField), '');
    await app.leave(tester);
    expect(await _draft(tester), isNull);

    await app.write(tester);
    expect(_text(tester), isEmpty);
  });

  testWidgets('쓰는 중에 알림으로 다른 화면이 열려도 글이 남는다', (tester) async {
    final app = _TestApp();
    await app.open(tester);
    await tester.enterText(find.byType(TextField), '쓰다 만 엽서');
    app.router.go('/other');
    await tester.pumpAndSettle();

    expect(find.byType(PostcardWriteScreen), findsNothing);
    expect(await _draft(tester), '쓰다 만 엽서');
  });

  testWidgets('앱이 뒤로 가면 바로 저장한다', (tester) async {
    final app = _TestApp();
    await app.open(tester);
    await tester.enterText(find.byType(TextField), '쓰다 만 엽서');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    addTearDown(
      () => tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      ),
    );

    expect(await _draft(tester), '쓰다 만 엽서');
  });

  testWidgets('보낸 글은 화면이 닫힌 뒤에도 초안으로 되살아나지 않는다', (tester) async {
    final app = _TestApp();
    await app.open(tester);
    await tester.enterText(find.byType(TextField), '보낼 엽서');
    await tester.pump();
    await tester.tap(find.text('이 엽서 보내기'));
    // 키보드가 닫히며 자동 수정이 뒤늦게 들어온 경우.
    tester.widget<TextField>(find.byType(TextField)).controller!.text =
        '보낼 엽서.';
    app.sends.single.complete(_postcard);
    await tester.pumpAndSettle();

    expect(find.text('엽서를 건넸어요'), findsOneWidget);
    expect(await _draft(tester), isNull);
    await app.leave(tester);
    expect(find.text('HOME'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(await _draft(tester), isNull);
  });

  testWidgets('보내기를 잇달아 눌러도 한 번만 보내고, 보내는 중에는 글을 고칠 수 없다', (tester) async {
    final app = _TestApp();
    await app.open(tester);
    await tester.enterText(find.byType(TextField), '보낼 엽서');
    await tester.pump();
    await tester.tap(find.text('이 엽서 보내기'));
    await tester.tap(find.text('이 엽서 보내기'));
    await tester.pump();

    expect(app.sends, hasLength(1));
    expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isTrue);

    app.sends.single.completeError(_timeout);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isFalse);
    expect(_text(tester), '보낼 엽서');
  });

  testWidgets('키보드가 내려가는 사이 위쪽 보내기를 다시 눌러도 한 번만 보낸다', (tester) async {
    final app = _TestApp();
    await app.open(tester);
    await tester.enterText(find.byType(TextField), '보낼 엽서');
    tester.view.viewInsets = FakeViewPadding(
      bottom: 300 * tester.view.devicePixelRatio,
    );
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    final send = tester.getCenter(find.text('보내기'));
    await tester.tapAt(send);
    app.sends.single.complete(_postcard);
    // 답은 왔지만 키보드는 아직 다 내려가지 않았다.
    for (var frame = 0; frame < 6; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(find.text('보내기'), findsNothing);
      await tester.tapAt(send);
    }
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(app.sends, hasLength(1));
    expect(find.byType(SnackBar), findsNothing);
    expect(find.text('엽서를 건넸어요'), findsOneWidget);
  });

  testWidgets('보내는 중에 뒤로 가도 아래 화면까지 닫지 않는다', (tester) async {
    final app = _TestApp();
    await app.open(tester);
    await tester.enterText(find.byType(TextField), '보낼 엽서');
    await tester.pump();
    await tester.tap(find.text('이 엽서 보내기'));
    await tester.pump();
    await tester.tap(find.byTooltip('뒤로 가기'));
    // 화면이 닫히는 동안 결과가 온다.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(PostcardWriteScreen), findsOneWidget);
    app.sends.single.complete(_postcard);
    await tester.pumpAndSettle();

    expect(find.text('HOME'), findsOneWidget);
    expect(await _draft(tester), isNull);
  });

  testWidgets('보내는 중에 나갔다 다시 열면 이어서 기다리다가 봉한다', (tester) async {
    final app = _TestApp();
    await app.open(tester);
    await tester.enterText(find.byType(TextField), '보낼 엽서');
    await tester.pump();
    await tester.tap(find.text('이 엽서 보내기'));
    await tester.pump();
    app.router.pop();
    await _pumpRoute(tester);
    expect(find.text('HOME'), findsOneWidget);

    app.router.push('/write');
    await _pumpRoute(tester);
    expect(_text(tester), '보낼 엽서');
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    expect(app.sends, hasLength(1));

    app.sends.single.complete(_postcard);
    await tester.pumpAndSettle();
    expect(find.text('엽서를 건넸어요'), findsOneWidget);
    expect(find.text('이 엽서 보내기'), findsNothing);
    expect(await _draft(tester), isNull);
    await app.leave(tester);
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('움직임을 줄이는 설정에서는 보낸 뒤 바로 봉한 봉투를 보여 준다', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final app = _TestApp();
    await app.open(tester);
    await tester.enterText(find.byType(TextField), '보낼 엽서');
    await tester.pump();
    await tester.tap(find.text('이 엽서 보내기'));
    app.sends.single.complete(_postcard);
    await tester.pump();
    await tester.pump();
    expect(find.text('엽서를 건넸어요'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('실패 안내의 다시 시도는 화면을 나가면 함께 사라진다', (tester) async {
    final app = _TestApp();
    await app.open(tester);
    await tester.enterText(find.byType(TextField), '보낼 엽서');
    await tester.pump();
    await tester.tap(find.text('이 엽서 보내기'));
    app.sends.single.completeError(_timeout);
    await tester.pumpAndSettle();
    expect(find.text('응답 시간 초과'), findsOneWidget);

    await tester.tap(find.text('다시 시도'));
    await tester.pump();
    expect(app.sends, hasLength(2));
    app.sends.last.completeError(_timeout);
    await tester.pumpAndSettle();
    expect(find.text('다시 시도'), findsOneWidget);

    await app.leave(tester);
    expect(find.text('HOME'), findsOneWidget);
    expect(find.text('다시 시도'), findsNothing);
    expect(await _draft(tester), '보낼 엽서');
  });

  testWidgets('앞서 보낸 엽서가 있으면 쓴 글을 남기고 보낸 엽서를 열어 준다', (tester) async {
    final app = _TestApp();
    await app.open(tester);
    await tester.enterText(find.byType(TextField), '고친 글');
    await tester.pump();
    await tester.tap(find.text('이 엽서 보내기'));
    app.sends.single.completeError(
      const NetworkException(
        type: NetworkExceptionType.badResponse,
        message: '상대의 답 엽서를 기다리고 있습니다.',
        statusCode: 409,
        code: 'POSTCARD_REPLY_NOT_RECEIVED',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('지금 쓴 글은 보내지 않고 남겨 뒀어요'), findsOneWidget);
    expect(find.text('다시 시도'), findsNothing);
    expect(_text(tester), '고친 글');
    expect(await _draft(tester), '고친 글');

    await tester.tap(find.text('보낸 엽서 보기'));
    await tester.pumpAndSettle();
    expect(find.text('THREAD match-1'), findsOneWidget);
    app.router.pop();
    await tester.pumpAndSettle();
    expect(_text(tester), '고친 글');
  });

  testWidgets('불러오지 못하면 기다리지 않고 알리고 다시 시도로 연다', (tester) async {
    final app = _TestApp();
    for (final (error, message) in <(Object, String)>[
      (
        const NetworkException(
          type: NetworkExceptionType.badResponse,
          message: '매칭을 찾을 수 없습니다.',
          statusCode: 404,
          code: 'MATCH_NOT_FOUND',
        ),
        '매칭을 찾을 수 없습니다.',
      ),
      (const FormatException('data 형식이 다름'), '닮은 순간을 불러오지 못했어요.'),
    ]) {
      app.matches.error = error;
      await app.open(tester);
      expect(find.text(message), findsOneWidget);
      expect(find.byType(TextField), findsNothing);

      app.matches.error = null;
      await tester.tap(find.text('다시 시도'));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });
}

const _timeout = NetworkException(
  type: NetworkExceptionType.receiveTimeout,
  message: '응답 시간 초과',
);

Future<String?> _draft(WidgetTester tester) async =>
    (await PostcardDraftPreferences.read('match-1'))?.text;

String _text(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).controller!.text;

/// 보내는 중에는 로딩 표시가 계속 돌아 pumpAndSettle을 쓸 수 없다.
Future<void> _pumpRoute(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await tester.pump();
}

final class _TestApp {
  final sends = <Completer<Postcard>>[];
  final matches = _Matches();
  late GoRouter router;

  Future<void> open(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    router = GoRouter(
      initialLocation: '/below',
      routes: [
        GoRoute(path: '/below', builder: (_, _) => const Text('BELOW')),
        GoRoute(
          path: '/home',
          builder: (_, _) => const Scaffold(body: Text('HOME')),
        ),
        GoRoute(path: '/other', builder: (_, _) => const Text('OTHER')),
        GoRoute(
          path: '/write',
          // 화면이 밀려 나가는 동안의 동작도 보려고 전환이 있는 페이지로 연다.
          pageBuilder: (_, _) => const MaterialPage<void>(
            child: PostcardWriteScreen(matchId: 'match-1'),
          ),
        ),
        GoRoute(
          path: '/postcards/match/:id',
          builder: (_, state) => Text('THREAD ${state.pathParameters['id']}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          matchRepositoryProvider.overrideWithValue(matches),
          postcardRepositoryProvider.overrideWithValue(_Sender(sends)),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    router.push('/home');
    await tester.pumpAndSettle();
    await write(tester);
  }

  Future<void> write(WidgetTester tester) async {
    router.push('/write');
    await tester.pumpAndSettle();
  }

  Future<void> leave(WidgetTester tester) async {
    await tester.tap(find.byTooltip('뒤로 가기'));
    await tester.pumpAndSettle();
    expect(find.byType(PostcardWriteScreen), findsNothing);
  }
}

final class _Sender implements PostcardRepository {
  _Sender(this.sends);

  final List<Completer<Postcard>> sends;

  @override
  Future<Postcard> sendPostcard({
    required String matchId,
    required String content,
    required String idempotencyKey,
  }) {
    final completer = Completer<Postcard>();
    sends.add(completer);
    return completer.future;
  }
}

final class _Matches implements MatchRepository {
  Object? error;

  @override
  Future<MatchDetail> getMatchDetail(String matchId) async {
    if (error case final error?) throw error;
    return MatchDetail.preview(
      id: matchId,
      myPhotoId: 'photo-1',
      myImageUrl: 'https://example.com/mine.jpg',
      partnerImageUrl: 'https://example.com/partner.jpg',
      matchedAt: DateTime.utc(2026, 12, 7),
      explanation: '',
      postcardPermission: PostcardPermission.canSend,
    );
  }
}

final _postcard = Postcard(
  id: 'postcard-1',
  matchId: 'match-1',
  sender: const PostcardUser(id: 'me', nickname: '나', profileImageUrl: null),
  receiver: const PostcardUser(
    id: 'partner',
    nickname: '산책',
    profileImageUrl: null,
  ),
  content: '보낼 엽서',
  isRead: false,
  readAt: null,
  sentAt: DateTime.utc(2026, 12, 7),
  momentThumbnailUrl: 'https://example.com/photo.jpg',
);
