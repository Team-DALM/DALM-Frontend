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

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _moveToNextScreen();
  }

  Future<void> _moveToNextScreen() async {
    final nextRouteFuture = _resolveNextRoute();

    // 스플래시 화면 최소 2초 유지
    await Future<void>.delayed(const Duration(seconds: 2));
    final nextRoute = await nextRouteFuture;

    if (!mounted) return;

    // 로그인 상태에 맞는 화면으로 이동
    context.go(nextRoute);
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
    return ColoredBox(
      color: DalmColors.background,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: reducedMotion ? 1 : 0, end: 1),
        duration: reducedMotion
            ? Duration.zero
            : const Duration(milliseconds: 1700),
        curve: Curves.linear,
        builder: (context, progress, _) {
          final caption = const Interval(
            .68,
            1,
            curve: Curves.easeOut,
          ).transform(progress);
          return Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: Semantics(
                  label: 'DALM',
                  image: true,
                  child: CustomPaint(
                    size: const Size(200, 84),
                    painter: _IntroWordmark(progress),
                  ),
                ),
              ),
              Center(
                child: Transform.translate(
                  offset: const Offset(0, 72),
                  child: FadeTransition(
                    opacity: AlwaysStoppedAnimation(caption),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 72,
                          height: 1,
                          color: DalmColors.emotionalAccent,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          '서로 다른 하루가 잠시 서로를 닮았어요.',
                          textAlign: TextAlign.center,
                          style: DalmTypography.serifBody,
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
                      child: const Text(
                        '사진 한 장에서 시작되는 우연',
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

class _IntroWordmark extends CustomPainter {
  const _IntroWordmark(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final morph = const Interval(
      .18,
      .64,
      curve: Curves.easeInOutCubic,
    ).transform(progress);
    final radius = 38 - 18 * morph;
    final black = Paint()
      ..color = DalmColors.textPrimary
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 6 - 2 * morph;
    final gold = Paint()
      ..color = DalmColors.emotionalAccent
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = black.strokeWidth;
    final y = 42 + 12 * morph;
    final d = Offset(77 - 42 * morph, y);
    final a = Offset(123 - 37 * morph, y);
    canvas.drawCircle(d, radius, black);
    canvas.drawCircle(a, radius, gold);

    final stems = const Interval(
      .49,
      .77,
      curve: Curves.easeOut,
    ).transform(progress);
    if (stems > 0) {
      canvas.drawLine(
        d.translate(radius, 0),
        d.translate(radius, -45 * stems),
        black,
      );
      canvas.drawLine(
        a.translate(radius, -18 * stems),
        a.translate(radius, 20 * stems),
        gold,
      );
      canvas.drawLine(Offset(121, 74), Offset(121, 74 - 65 * stems), black);
    }
    final finish = const Interval(
      .61,
      .86,
      curve: Curves.easeOut,
    ).transform(progress);
    if (finish > 0) {
      final m = Path()
        ..moveTo(137, 74)
        ..lineTo(137, 49)
        ..cubicTo(137, 30, 162, 30, 162, 49)
        ..lineTo(162, 74);
      final arch = Path()
        ..moveTo(162, 49)
        ..cubicTo(162, 30, 187, 30, 187, 49)
        ..lineTo(187, 74);
      for (final path in [m, arch]) {
        final metric = path.computeMetrics().first;
        canvas.drawPath(metric.extractPath(0, metric.length * finish), black);
      }
    }
  }

  @override
  bool shouldRepaint(_IntroWordmark oldDelegate) =>
      oldDelegate.progress != progress;
}
