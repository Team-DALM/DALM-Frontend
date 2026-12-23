import 'package:dalm/core/network/retry_policy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/notification_data_providers.dart';

final unreadNotificationCountProvider =
    AsyncNotifierProvider<UnreadNotificationCountNotifier, int>(
      UnreadNotificationCountNotifier.new,
    );

final class UnreadNotificationCountNotifier extends AsyncNotifier<int> {
  @override
  Future<int> build() async {
    final repository = ref.watch(notificationRepositoryProvider);

    // 새로 받지 못했다고 안 읽은 표시를 끄지 않는다.
    // 계정이 바뀌었을 때는 AsyncLoading이라 앞 계정의 수를 이어 쓰지 않는다.
    final shown = state.asData?.value;
    for (var attempt = 0; ; attempt++) {
      try {
        return (await repository.getNotifications(size: 1)).unreadCount;
      } on Object catch (error) {
        if (shown == null) rethrow;
        // 오류를 내지 않으면 자동 재시도가 돌지 않으므로 같은 규칙으로 직접 한다.
        final delay = dalmRetry(attempt, error);
        if (delay != null) await Future<void>.delayed(delay);
        if (delay == null || !ref.mounted) {
          return state.asData?.value ?? shown;
        }
      }
    }
  }

  void setCount(int count) {
    state = AsyncData(count < 0 ? 0 : count);
  }
}
