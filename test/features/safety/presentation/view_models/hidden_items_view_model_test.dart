import 'dart:async';

import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/core/network/dio_provider.dart';
import 'package:dalm/features/match/data/providers/match_data_providers.dart';
import 'package:dalm/features/postcard/domain/postcard_repository.dart';
import 'package:dalm/features/safety/presentation/view_models/hidden_items_view_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_safety_server.dart';

void main() {
  (ProviderContainer, FakeSafetyServer) setUpWith(
    FutureOr<FakeReply> Function(RequestOptions request) reply,
  ) {
    final server = FakeSafetyServer(reply);
    final container = ProviderContainer.test(
      overrides: [dioProvider.overrideWithValue(server.dio)],
    );
    container.listen(hiddenItemsProvider, (_, _) {});
    return (container, server);
  }

  FakeReply lists(RequestOptions request) => switch (request.path) {
    'moments' => page([
      hiddenMomentJson('match-1'),
      hiddenMomentJson('match-2'),
    ]),
    'postcards/received' => page([
      postcardJson('received-1', sentAt: '2026-11-20T06:00:00Z'),
    ]),
    'postcards/sent' => page([
      postcardJson('sent-1', sentAt: '2026-11-22T06:00:00Z'),
    ]),
    _ => failure(404, '없는 주소: ${request.path}'),
  };

  List<String?> matches(ProviderContainer container) => [
    for (final moment
        in container.read(hiddenItemsProvider).requireValue.moments)
      moment.matchId,
  ];
  List<String> postcards(ProviderContainer container) => [
    for (final entry
        in container.read(hiddenItemsProvider).requireValue.postcards)
      entry.postcard.id,
  ];

  test('숨긴 순간과 엽서를 불러오고, 엽서는 받은 것과 보낸 것을 최신순으로 섞는다', () async {
    final (container, server) = setUpWith(lists);
    expect(container.read(hiddenItemsProvider).isLoading, isTrue);

    final data = await container.read(hiddenItemsProvider.future);

    expect(matches(container), ['match-1', 'match-2']);
    expect(postcards(container), ['sent-1', 'received-1']);
    expect(data.postcards.map((entry) => entry.folder), [
      PostcardFolder.sent,
      PostcardFolder.received,
    ]);
    for (final request in server.requests) {
      if (request.path == 'moments') {
        expect(request.queryParameters['status'], 'HIDDEN');
      } else {
        expect(request.queryParameters['hidden'], isTrue);
      }
    }
  });

  test('순간과 엽서 모두 다음 페이지까지 이어서 불러온다', () async {
    final (container, _) = setUpWith((request) {
      final second = request.queryParameters['cursor'] == 'next-1';
      final number = second ? 2 : 1;
      final next = second ? null : 'next-1';
      return switch (request.path) {
        'moments' => page([hiddenMomentJson('match-$number')], next: next),
        'postcards/received' => page([
          postcardJson(
            'received-$number',
            sentAt: '2026-11-0${3 - number}T06:00:00Z',
          ),
        ], next: next),
        _ => page([]),
      };
    });
    await container.read(hiddenItemsProvider.future);
    expect(matches(container), ['match-1', 'match-2']);
    expect(postcards(container), ['received-1', 'received-2']);
  });

  test('서버가 같은 다음 페이지를 되풀이하면 오류로 끝낸다', () async {
    final (container, _) = setUpWith(
      (request) => request.path == 'moments'
          ? page([hiddenMomentJson('match-1')], next: 'same')
          : page([]),
    );
    await expectLater(
      container.read(hiddenItemsProvider.future),
      throwsFormatException,
    );
  });

  test('하나라도 불러오지 못하면 오류로 두고, 새로고침하면 다시 채운다', () async {
    var fail = true;
    final (container, _) = setUpWith(
      (request) => fail && request.path == 'postcards/sent'
          ? failure(500, '실패')
          : lists(request),
    );
    await expectLater(
      container.read(hiddenItemsProvider.future),
      throwsA(isA<NetworkException>()),
    );
    expect(container.read(hiddenItemsProvider).hasError, isTrue);

    fail = false;
    await container.read(hiddenItemsProvider.notifier).refresh();
    expect(matches(container), ['match-1', 'match-2']);
  });

  test('다시 표시한 항목만 목록에서 뺀다', () async {
    final (container, _) = setUpWith(lists);
    await container.read(hiddenItemsProvider.future);
    final viewModel = container.read(hiddenItemsProvider.notifier);

    viewModel.removeMoment('match-1');
    expect(matches(container), ['match-2']);
    expect(postcards(container), ['sent-1', 'received-1']);

    viewModel.removePostcard('sent-1');
    expect(matches(container), ['match-2']);
    expect(postcards(container), ['received-1']);
  });

  for (final (name, path, idKey, provider) in [
    (
      '순간',
      'matches/match-1/visibility',
      'match_id',
      updateMatchVisibilityProvider,
    ),
    (
      '엽서',
      'postcards/match-1/visibility',
      'postcard_id',
      updatePostcardVisibilityProvider,
    ),
  ]) {
    group('$name 다시 표시 요청', () {
      Future<void> restore(FakeReply reply, [void Function(Object?)? body]) {
        final (container, server) = setUpWith((request) {
          if (request.path != path) return page([]);
          body?.call(request.data);
          return reply;
        });
        addTearDown(() => expect(server.log, contains('PATCH $path')));
        return container.read(provider)('match-1', false);
      }

      test('숨김을 푼 응답이면 끝난다', () async {
        Object? sent;
        await restore(
          ok({idKey: 'match-1', 'hidden': false}),
          (body) => sent = body,
        );
        expect(sent, {'hidden': false});
      });

      test('실패하면 오류를 알린다', () async {
        await expectLater(
          restore(failure(404, '찾을 수 없습니다.')),
          throwsA(isA<NetworkException>()),
        );
      });

      test('여전히 숨김이라는 응답이면 성공으로 보지 않는다', () async {
        await expectLater(
          restore(ok({idKey: 'match-1', 'hidden': true})),
          throwsA(isA<NetworkException>()),
        );
      });
    });
  }

  test('서버 문구가 아닌 오류는 안내 문구로 바꾼다', () {
    expect(
      HiddenItemsViewModel.messageFor(
        const NetworkException(
          type: NetworkExceptionType.badResponse,
          message: '서버 문구',
        ),
      ),
      '서버 문구',
    );
    expect(
      HiddenItemsViewModel.messageFor(const FormatException('내부 오류')),
      '숨긴 항목을 처리하지 못했어요. 다시 시도해주세요.',
    );
  });
}
