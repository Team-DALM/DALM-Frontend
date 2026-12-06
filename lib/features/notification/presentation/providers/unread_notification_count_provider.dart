import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/notification_data_providers.dart';

final unreadNotificationCountProvider =
    AsyncNotifierProvider<UnreadNotificationCountNotifier, int>(
      UnreadNotificationCountNotifier.new,
    );

final class UnreadNotificationCountNotifier extends AsyncNotifier<int> {
  @override
  Future<int> build() async {
    final page = await ref
        .read(notificationRepositoryProvider)
        .getNotifications(size: 1);
    return page.unreadCount;
  }

  void setCount(int count) {
    state = AsyncData(count < 0 ? 0 : count);
  }
}
