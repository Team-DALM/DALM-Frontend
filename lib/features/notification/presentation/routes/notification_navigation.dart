import 'package:dalm/app/router/app_routes.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// 알림으로 바로 연 화면에서 뒤로 갔을 때 돌아갈 탭 경로.
///
/// 바텀 네비게이션 없이 열리는 상세 화면만 돌아갈 곳이 필요하다.
/// 탭 화면이나 로그인 같은 진입 화면이면 null을 돌려준다.
String? notificationBackLocation(String location) {
  final path = Uri.parse(location).path;

  if (path == AppRoutes.notifications) return AppRoutes.home;
  if (path.startsWith('${AppRoutes.postcards}/')) return AppRoutes.postcards;
  if (path.startsWith('/matches/') || path == AppRoutes.matching) {
    return AppRoutes.moments;
  }
  return null;
}

/// 알림을 눌러 [location]으로 이동한다.
///
/// 상세 화면을 `go`로 바로 열면 스택에 그 화면 하나만 남는다.
/// 그러면 앱 바의 뒤로가기는 반응하지 않고 기기 뒤로가기는 앱을 닫는다.
/// 그래서 관련 탭을 먼저 열고 그 위에 상세 화면을 쌓는다.
void openNotificationLocation(GoRouter router, String location) {
  // 열려 있던 창(사진 고르기, 확인 창)은 화면을 옮겨도 남아 있으므로 먼저 닫는다.
  router.routerDelegate.navigatorKey.currentState?.popUntil(
    (route) => route.settings is Page,
  );

  final backLocation = notificationBackLocation(location);
  if (backLocation == null) {
    router.go(location);
    return;
  }

  router.go(backLocation);
  router.push<void>(location);
}
