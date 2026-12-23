import 'dart:async';

import 'package:dalm/core/network/dio_provider.dart';
import 'package:dalm/features/safety/presentation/view_models/block_user_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_safety_server.dart';

void main() {
  (ProviderContainer, FakeSafetyServer) setUpWith(
    FutureOr<FakeReply> Function() reply,
  ) {
    final server = FakeSafetyServer((_) => reply());
    final container = ProviderContainer.test(
      overrides: [dioProvider.overrideWithValue(server.dio)],
    );
    container.listen(blockUserViewModelProvider, (_, _) {});
    return (container, server);
  }

  test('차단하는 동안 진행 중으로 두고, 끝나면 성공을 알린다', () async {
    final gate = Completer<FakeReply>();
    final (container, server) = setUpWith(() => gate.future);
    final viewModel = container.read(blockUserViewModelProvider.notifier);

    final first = viewModel.block('user-1');
    expect(container.read(blockUserViewModelProvider).isBlocking, isTrue);
    // 진행 중에 또 누르면 요청을 보내지 않는다.
    expect(await viewModel.block('user-1'), isFalse);

    gate.complete(noContent);
    expect(await first, isTrue);
    expect(server.log, ['POST blocks/user-1']);
    final state = container.read(blockUserViewModelProvider);
    expect(state.isBlocking, isFalse);
    expect(state.errorMessage, isNull);
  });

  for (final (status, message) in [
    (422, '차단할 사용자 정보를 확인해주세요.'),
    (403, '해당 사용자를 차단할 수 없습니다.'),
    (404, '차단할 사용자를 찾을 수 없습니다.'),
    (409, '이미 차단한 사용자입니다.'),
    (500, '서버 문구'),
  ]) {
    test('$status 응답이면 "$message"로 알린다', () async {
      final (container, _) = setUpWith(() => failure(status, '서버 문구'));
      final succeeded = await container
          .read(blockUserViewModelProvider.notifier)
          .block('user-1');
      expect(succeeded, isFalse);
      final state = container.read(blockUserViewModelProvider);
      expect(state.isBlocking, isFalse);
      expect(state.errorMessage, message);
    });
  }

  test('실패한 뒤 다시 차단하면 앞의 오류 문구를 지운다', () async {
    var fail = true;
    final (container, _) = setUpWith(
      () => fail ? failure(500, '서버 문구') : noContent,
    );
    final viewModel = container.read(blockUserViewModelProvider.notifier);
    expect(await viewModel.block('user-1'), isFalse);

    fail = false;
    expect(await viewModel.block('user-1'), isTrue);
    expect(container.read(blockUserViewModelProvider).errorMessage, isNull);
  });
}
