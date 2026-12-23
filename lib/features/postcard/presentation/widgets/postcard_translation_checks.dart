import 'dart:async';

import 'package:flutter/foundation.dart';

/// 번역을 기다리는 엽서를 점점 뜸하게 다시 확인한다.
///
/// 다 쓰면(약 50초) 더 묻지 않는다. [restart]하거나 화면에 다시 들어오면 처음부터 확인한다.
class PostcardTranslationChecks {
  PostcardTranslationChecks({required this.check, required this.onChecked});

  final Future<void> Function(String postcardId) check;

  /// 확인이 끝날 때마다 부른다. 아직 기다리는 중이면 [schedule]을 다시 부르면 된다.
  final VoidCallback onChecked;

  static const _delays = [2, 3, 5, 8, 13, 20];
  final _timers = <String, Timer>{};
  final _attempts = <String, int>{};
  bool _isDisposed = false;

  void schedule(Iterable<String> postcardIds) {
    for (final id in postcardIds) {
      final attempt = _attempts[id] ?? 0;
      if (_timers.containsKey(id) || attempt >= _delays.length) continue;
      _timers[id] = Timer(Duration(seconds: _delays[attempt]), () async {
        _attempts.update(id, (count) => count + 1, ifAbsent: () => 1);
        await check(id);
        _timers.remove(id);
        if (!_isDisposed) onChecked();
      });
    }
  }

  /// 정해 둔 횟수를 다 썼는데도 번역이 오지 않았는지.
  bool isExhausted(String postcardId) =>
      (_attempts[postcardId] ?? 0) >= _delays.length;

  /// 처음부터 다시 확인한다.
  void restart() => _attempts.clear();

  void dispose() {
    _isDisposed = true;
    for (final timer in _timers.values) {
      timer.cancel();
    }
  }
}
