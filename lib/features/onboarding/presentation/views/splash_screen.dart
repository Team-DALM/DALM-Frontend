import 'dart:async';

import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/network/dio_provider.dart';
import 'package:dalm/core/storage/token_storage_provider.dart';

import '../../data/onboarding_intro_preferences.dart';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:dalm/features/notification/presentation/providers/fcm_registration_providers.dart';
import 'package:dalm/features/notification/presentation/routes/notification_navigation.dart';
import 'package:dalm/features/onboarding/presentation/widgets/dalm_intro_wordmark.dart';
import 'package:dalm/l10n/l10n.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  static const _minimumStay = Duration(milliseconds: 2600);

  @override
  void initState() {
    super.initState();
    _moveToNextScreen();
  }

  Future<void> _moveToNextScreen() async {
    final nextRouteFuture = _resolveNextRoute();

    // 로고가 다 펼쳐진 뒤 잠깐 머물 수 있게 최소 시간을 둔다.
    await Future<void>.delayed(_minimumStay);
    final nextRoute = await nextRouteFuture;

    if (!mounted) return;

    // 로그인 상태에 맞는 화면으로 이동한다.
    // 알림으로 앱을 열었으면 관련 탭 위에 알림 화면을 쌓아 뒤로 갈 곳을 남긴다.
    openNotificationLocation(GoRouter.of(context), nextRoute);
  }

  Future<String> _resolveNextRoute() async {
    var signedOutRoute = AppRoutes.onboarding;
    try {
      if (await OnboardingIntroPreferences.isComplete()) {
        signedOutRoute = AppRoutes.login;
      }
      final tokenStorage = ref.read(tokenStorageProvider);

      // 저장된 Refresh Token 확인
      final refreshToken = await tokenStorage.readRefreshToken();

      if (refreshToken == null || refreshToken.isEmpty) {
        return signedOutRoute;
      }

      signedOutRoute = AppRoutes.login;
      await OnboardingIntroPreferences.markComplete();
      try {
        // Refresh Token으로 새 로그인 토큰 발급
        await ref.read(tokenRefresherProvider).refreshTokens();
        await ref.read(startFcmRegistrationProvider)();
        final notificationLocation = ref
            .read(pendingNotificationLocationProvider.notifier)
            .take();
        if (notificationLocation != null) return notificationLocation;
        return AppRoutes.home;
      } on DioException catch (error) {
        final statusCode = error.response?.statusCode;

        if (statusCode == 400 ||
            statusCode == 401 ||
            statusCode == 403 ||
            statusCode == 422) {
          // 유효하지 않은 로그인 토큰 삭제
          await tokenStorage.clearTokens();
          return signedOutRoute;
        }

        return signedOutRoute;
      } on StateError {
        return signedOutRoute;
      }
    } on Object {
      return signedOutRoute;
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: _SplashContent());
  }
}

class _SplashContent extends StatelessWidget {
  const _SplashContent();

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final l10n = context.l10n;
    return ColoredBox(
      color: DalmColors.background,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: reducedMotion ? 1 : 0, end: 1),
        duration: reducedMotion
            ? Duration.zero
            : const Duration(milliseconds: 2000),
        curve: Curves.linear,
        builder: (context, progress, _) {
          final caption = const Interval(
            .74,
            1,
            curve: Curves.easeOut,
          ).transform(progress);
          return Stack(
            fit: StackFit.expand,
            children: [
              Center(child: DalmIntroWordmark(progress: progress)),
              Center(
                child: Transform.translate(
                  offset: const Offset(0, 62),
                  child: FadeTransition(
                    opacity: AlwaysStoppedAnimation(caption),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 72,
                          height: 1,
                          color: DalmColors.warmBorder,
                        ),
                        const SizedBox(height: 14),
                        // 로고보다 넓어지지 않게 두 줄로 나눈다.
                        Text(
                          l10n.onboardingSplashCaption,
                          textAlign: TextAlign.center,
                          style: DalmTypography.serifBody.copyWith(
                            fontSize: 14,
                            height: 1.6,
                            color: DalmColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Opacity(
                      opacity: caption,
                      child: Text(
                        l10n.onboardingSplashTagline,
                        style: DalmTypography.caption,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
