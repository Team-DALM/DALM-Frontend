import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/app/router/dalm_fade_page.dart';
import 'package:dalm/features/auth/presentation/views/login_screen.dart';
import 'package:dalm/features/auth/presentation/widgets/session_end_notice.dart';
import 'package:dalm/features/onboarding/presentation/views/onboarding_screen.dart';
import 'package:dalm/features/onboarding/presentation/views/splash_screen.dart';
import 'package:go_router/go_router.dart';

final authRootRoutes = <RouteBase>[
  GoRoute(
    path: AppRoutes.splash,
    builder: (context, state) {
      return const SplashScreen();
    },
  ),
  GoRoute(
    path: AppRoutes.onboarding,
    pageBuilder: (context, state) {
      return DalmFadePage(key: state.pageKey, child: const OnboardingScreen());
    },
  ),
  GoRoute(
    path: AppRoutes.login,
    pageBuilder: (context, state) {
      return DalmFadePage(
        key: state.pageKey,
        child: const SessionEndNotice(child: LoginScreen()),
      );
    },
  ),
];
