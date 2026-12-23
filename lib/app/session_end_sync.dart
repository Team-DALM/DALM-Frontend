import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/auth/session_end.dart';
import '../core/storage/token_storage_provider.dart';
import '../features/home/presentation/view_models/home_view_model.dart';
import '../features/notification/presentation/providers/fcm_registration_providers.dart';
import '../features/notification/presentation/providers/unread_notification_count_provider.dart';
import '../features/notification/presentation/view_models/notification_list_view_model.dart';
import '../features/photo/presentation/view_models/photo_upload_task_view_model.dart';
import '../features/profile/presentation/view_models/profile_view_model.dart';
import 'router/app_router.dart';
import 'router/app_routes.dart';

/// 이전 사용자의 사진과 데이터를 메모리에서 비운다.
///
/// 로그아웃·탈퇴와, 서버가 로그인을 끝냈을 때가 함께 쓴다. 서버에서 받은
/// 데이터는 [accountSessionProvider]를 보는 네트워크 클라이언트와 함께
/// 버려지고, 그것만으로 부족한 것은 여기서 따로 비운다.
final dropSessionDataProvider = Provider<void Function()>((ref) {
  return () {
    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages();
    if (ref.exists(photoUploadTaskProvider)) {
      ref.read(photoUploadTaskProvider.notifier).clear();
    }
    // 아무도 보지 않는 동안 무효가 된 provider는 계정이 바뀐 것을 알아채지 못해
    // 앞 사람의 값을 이어 쓸 수 있다. 처음부터 다시 받게 한다.
    ref
      ..invalidate(homeViewModelProvider, asReload: true)
      ..invalidate(notificationListViewModelProvider, asReload: true)
      ..invalidate(unreadNotificationCountProvider, asReload: true)
      ..invalidate(profileViewModelProvider, asReload: true);
    ref.read(pendingNotificationLocationProvider.notifier).take();
    ref.read(accountSessionProvider.notifier).reset();
  };
});

/// 쓰는 중에 서버가 로그인을 끝내면 로그인 화면으로 한 번 보낸다.
///
/// 이유는 [sessionEndProvider]에 남겨 두고 로그인 화면이 가져가 안내한다.
class SessionEndSync extends ConsumerWidget {
  const SessionEndSync({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(sessionEndProvider, (_, reason) {
      if (reason != null) _onSessionEnded(ref);
    });
    return child;
  }

  void _onSessionEnded(WidgetRef ref) {
    final router = ref.read(appRouterProvider);
    if (router.routerDelegate.currentConfiguration.isEmpty) return;

    switch (router.state.uri.path) {
      // 시작 화면은 떠날 때 스스로 이 이유를 보고 로그인으로 간다.
      case AppRoutes.splash:
        return;
      // 이미 로그인 전 화면이면 알릴 것이 없다.
      case AppRoutes.onboarding || AppRoutes.login:
        ref.read(sessionEndProvider.notifier).take();
      default:
        ref.read(dropSessionDataProvider)();
        router.go(AppRoutes.login);
    }
  }
}
