import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 서버가 저장된 로그인을 더 받아 주지 않는 이유.
enum SessionEndReason {
  /// 로그인이 만료됐거나 다른 곳에서 끊겼다.
  expired,

  /// 이용이 제한된 계정이다.
  restricted,
}

/// 서버가 로그인을 끝낸 이유. 로그인 화면이 안내할 때까지 들고 있는다.
final sessionEndProvider = NotifierProvider<SessionEnd, SessionEndReason?>(
  SessionEnd.new,
);

final class SessionEnd extends Notifier<SessionEndReason?> {
  bool _leaving = false;
  SessionEndReason? _held;

  @override
  SessionEndReason? build() => null;

  /// 여러 요청이 함께 거절돼도 먼저 온 이유 하나만 남긴다.
  void report(SessionEndReason reason) {
    if (_leaving) {
      _held ??= reason;
      return;
    }
    state ??= reason;
  }

  SessionEndReason? take() {
    final reason = state;
    state = null;
    return reason;
  }

  /// 로그아웃이나 탈퇴처럼 사용자가 스스로 나가는 [leave] 동안에는 알리지 않는다.
  /// 나가지 못했는데 그사이 로그인이 끝나 있었으면 그때 알린다.
  Future<void> leaveOnPurpose(Future<void> Function() leave) async {
    _leaving = true;
    try {
      await leave();
      _held = null;
    } finally {
      _leaving = false;
      final held = _held;
      _held = null;
      if (held != null) report(held);
    }
  }
}
