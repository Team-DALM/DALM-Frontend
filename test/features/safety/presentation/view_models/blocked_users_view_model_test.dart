import 'dart:async';

import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/core/network/dio_provider.dart';
import 'package:dalm/features/safety/presentation/view_models/blocked_users_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_safety_server.dart';

void main() {
  (ProviderContainer, FakeSafetyServer) setUpWith(
    FutureOr<FakeReply> Function(String method, String? cursor) reply,
  ) {
    final server = FakeSafetyServer(
      (request) =>
          reply(request.method, request.queryParameters['cursor'] as String?),
    );
    final container = ProviderContainer.test(
      overrides: [dioProvider.overrideWithValue(server.dio)],
    );
    container.listen(blockedUsersProvider, (_, _) {});
    return (container, server);
  }

  List<String> names(ProviderContainer container) => [
    for (final user in container.read(blockedUsersProvider).requireValue)
      user.nickname,
  ];

  final twoUsers = page([
    blockedUserJson('user-1', '첫째'),
    blockedUserJson('user-2', '둘째'),
  ]);

  test('다음 페이지까지 이어서 모두 불러온다', () async {
    final (container, server) = setUpWith(
      (_, cursor) => cursor == null
          ? page([blockedUserJson('user-1', '첫째')], next: 'next-1')
          : page([blockedUserJson('user-2', '둘째')]),
    );
    expect(container.read(blockedUsersProvider).isLoading, isTrue);

    await container.read(blockedUsersProvider.future);

    expect(names(container), ['첫째', '둘째']);
    expect(server.requests.map((r) => r.queryParameters['cursor']), [
      null,
      'next-1',
    ]);
  });

  test('서버가 같은 다음 페이지를 되풀이하면 끝없이 부르지 않고 오류로 끝낸다', () async {
    final (container, server) = setUpWith(
      (_, _) => page([blockedUserJson('user-1', '첫째')], next: 'same'),
    );
    await expectLater(
      container.read(blockedUsersProvider.future),
      throwsFormatException,
    );
    expect(server.requests, hasLength(2));
  });

  test('불러오지 못하면 오류로 두고, 새로고침하면 다시 채운다', () async {
    var fail = true;
    final (container, _) = setUpWith(
      (_, _) => fail ? failure(500, '잠시 후 다시 시도해주세요.') : twoUsers,
    );
    await expectLater(
      container.read(blockedUsersProvider.future),
      throwsA(isA<NetworkException>()),
    );
    final error = container.read(blockedUsersProvider).error!;
    expect(BlockedUsersViewModel.messageFor(error), '잠시 후 다시 시도해주세요.');

    fail = false;
    await container.read(blockedUsersProvider.notifier).refresh();
    expect(names(container), ['첫째', '둘째']);
  });

  test('새로고침에 실패해도 보고 있던 목록은 남는다', () async {
    var fail = false;
    final (container, _) = setUpWith(
      (_, _) => fail ? failure(500, '실패') : twoUsers,
    );
    await container.read(blockedUsersProvider.future);

    fail = true;
    await expectLater(
      container.read(blockedUsersProvider.notifier).refresh(),
      throwsA(isA<NetworkException>()),
    );
    expect(names(container), ['첫째', '둘째']);
  });

  test('차단을 풀면 그 사람만 목록에서 빠진다', () async {
    final (container, server) = setUpWith(
      (method, _) => method == 'DELETE' ? noContent : twoUsers,
    );
    await container.read(blockedUsersProvider.future);

    await container.read(blockedUsersProvider.notifier).unblock('user-1');

    expect(server.log, ['GET blocks', 'DELETE blocks/user-1']);
    expect(names(container), ['둘째']);
  });

  test('차단을 풀지 못하면 목록을 그대로 두고, 다시 풀 수 있다', () async {
    var fail = true;
    final (container, server) = setUpWith((method, _) {
      if (method == 'GET') return twoUsers;
      return fail ? failure(500, '실패') : noContent;
    });
    await container.read(blockedUsersProvider.future);
    final viewModel = container.read(blockedUsersProvider.notifier);

    await expectLater(
      viewModel.unblock('user-1'),
      throwsA(isA<NetworkException>()),
    );
    expect(names(container), ['첫째', '둘째']);

    fail = false;
    await viewModel.unblock('user-1');
    expect(names(container), ['둘째']);
    expect(server.log.where((line) => line.startsWith('DELETE')), hasLength(2));
  });

  test('푸는 중에 또 눌러도 요청은 한 번만 보낸다', () async {
    final gate = Completer<FakeReply>();
    final (container, server) = setUpWith(
      (method, _) => method == 'DELETE' ? gate.future : twoUsers,
    );
    await container.read(blockedUsersProvider.future);
    final viewModel = container.read(blockedUsersProvider.notifier);

    final first = viewModel.unblock('user-1');
    await viewModel.unblock('user-1');
    gate.complete(noContent);
    await first;

    expect(server.log.where((line) => line.startsWith('DELETE')), hasLength(1));
  });

  test('상태 코드에 맞는 문구를 고른다', () {
    NetworkException error(int status) => NetworkException(
      type: NetworkExceptionType.badResponse,
      message: '서버 문구',
      statusCode: status,
    );
    String message(Object error) => BlockedUsersViewModel.messageFor(error);

    expect(message(error(422)), '차단할 사용자 정보를 확인해주세요.');
    expect(message(error(403)), '해당 요청을 처리할 권한이 없습니다.');
    expect(message(error(404)), '해당 사용자를 찾을 수 없습니다.');
    expect(message(error(500)), '서버 문구');
    expect(
      message(const FormatException('내부 오류')),
      '차단 사용자 정보를 처리하는 중 오류가 발생했습니다.',
    );
  });
}
