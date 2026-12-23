import 'package:dalm/core/network/auth/session_end.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProviderContainer container;
  late SessionEnd sessionEnd;
  late List<SessionEndReason?> changes;

  setUp(() {
    container = ProviderContainer.test();
    changes = [];
    container.listen(sessionEndProvider, (_, next) => changes.add(next));
    sessionEnd = container.read(sessionEndProvider.notifier);
  });

  test('여러 번 알려도 먼저 온 이유로 한 번만 바뀐다', () {
    sessionEnd
      ..report(SessionEndReason.restricted)
      ..report(SessionEndReason.expired)
      ..report(SessionEndReason.restricted);

    expect(changes, [SessionEndReason.restricted]);
    expect(sessionEnd.take(), SessionEndReason.restricted);
    expect(sessionEnd.take(), isNull);
  });

  test('스스로 나가는 동안 끝난 로그인은 알리지 않는다', () async {
    await sessionEnd.leaveOnPurpose(() async {
      sessionEnd.report(SessionEndReason.expired);
    });

    expect(changes, isEmpty);
    expect(container.read(sessionEndProvider), isNull);
  });

  test('나가지 못했는데 로그인이 끝나 있었으면 그때 알린다', () async {
    await expectLater(
      sessionEnd.leaveOnPurpose(() async {
        sessionEnd.report(SessionEndReason.expired);
        throw StateError('탈퇴 실패');
      }),
      throwsStateError,
    );

    expect(changes, [SessionEndReason.expired]);
  });

  test('나가기에 실패한 뒤에는 다시 알린다', () async {
    await expectLater(
      sessionEnd.leaveOnPurpose(() async => throw StateError('로그아웃 실패')),
      throwsStateError,
    );
    expect(changes, isEmpty);

    sessionEnd.report(SessionEndReason.restricted);
    expect(changes, [SessionEndReason.restricted]);
  });
}
