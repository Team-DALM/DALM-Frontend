import 'dart:async';

import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/core/network/auth/session_end.dart';
import 'package:dalm/core/network/dio_provider.dart';
import 'package:dalm/core/storage/token_storage_provider.dart';
import 'package:dalm/core/widgets/dalm_button.dart';
import 'package:dalm/core/widgets/dalm_word_text.dart';

import '../../data/onboarding_intro_preferences.dart';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:dalm/features/home/presentation/view_models/home_view_model.dart';
import 'package:dalm/features/notification/presentation/providers/fcm_registration_providers.dart';
import 'package:dalm/features/notification/presentation/providers/unread_notification_count_provider.dart';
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

  /// 다시 시도가 바로 실패해도 눌린 것이 보이게 두는 시간.
  static const _minimumRetry = Duration(milliseconds: 600);

  /// 앱을 연 알림을 기다리는 최대 시간. 보통은 바로 온다.
  static const _initialNotificationTimeout = Duration(seconds: 2);

  late final AppLifecycleListener _lifecycle;

  /// 로그인 상태를 확인하지 못해 다시 시도하기를 기다리는지.
  bool _checkFailed = false;
  bool _isRetrying = false;
  bool _storageReadFailed = false;

  @override
  void initState() {
    super.initState();
    // 연결을 고치고 돌아오면 버튼을 누르지 않아도 한 번 더 확인한다.
    _lifecycle = AppLifecycleListener(onResume: _retry);
    // 로고가 다 펼쳐진 뒤 잠깐 머물 수 있게 최소 시간을 둔다.
    _moveToNextScreen(minimumStay: _minimumStay);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _retry() async {
    if (!_checkFailed || _isRetrying) return;
    setState(() => _isRetrying = true);
    await _moveToNextScreen(minimumStay: _minimumRetry);
  }

  Future<void> _moveToNextScreen({required Duration minimumStay}) async {
    final nextRouteFuture = _resolveNextRoute();
    await Future<void>.delayed(minimumStay);
    var nextRoute = await nextRouteFuture;

    if (!mounted) return;

    if (nextRoute == null) {
      setState(() {
        _checkFailed = true;
        _isRetrying = false;
      });
      return;
    }

    if (nextRoute == AppRoutes.home) {
      // 홈을 미리 부르다 서버가 로그인을 끝냈으면 로그인 화면이 이유를 알려 준다.
      nextRoute = ref.read(sessionEndProvider) != null
          ? AppRoutes.login
          : ref.read(pendingNotificationLocationProvider.notifier).take() ??
                AppRoutes.home;
    }

    // 로그인 상태에 맞는 화면으로 이동한다.
    // 알림으로 앱을 열었으면 관련 탭 위에 알림 화면을 쌓아 뒤로 갈 곳을 남긴다.
    openNotificationLocation(GoRouter.of(context), nextRoute);
  }

  /// 다음에 열 화면. 로그인 상태를 확인하지 못했으면 `null`이고, 그때는
  /// 멀쩡한 로그인을 버리지 않도록 이 화면에 머물며 다시 시도하게 한다.
  Future<String?> _resolveNextRoute() async {
    final signedOutRoute = await _isIntroComplete()
        ? AppRoutes.login
        : AppRoutes.onboarding;
    if (!mounted) return null;
    final tokenStorage = ref.read(tokenStorageProvider);

    // 저장된 Refresh Token 확인
    final String? refreshToken;
    try {
      refreshToken = await tokenStorage.readRefreshToken();
    } on Object {
      // 기기가 잠겨 있을 때처럼 잠깐 못 읽는 일이 있어 한 번은 다시 시도하게 한다.
      // 또 못 읽으면 갇히지 않게 로그인으로 보낸다. 토큰은 지우지 않는다.
      if (_storageReadFailed) return signedOutRoute;
      _storageReadFailed = true;
      return null;
    }

    if (refreshToken == null || refreshToken.isEmpty) return signedOutRoute;
    await _markIntroComplete();
    if (!mounted) return null;

    try {
      // Refresh Token으로 새 로그인 토큰 발급
      await ref.read(tokenRefresherProvider).refreshTokens();
    } on StateError {
      return AppRoutes.login;
    } on DioException catch (error) {
      if (!_isRejected(error)) return null;
      // 유효하지 않은 로그인 토큰 삭제
      try {
        await tokenStorage.clearTokens();
      } on Object {
        // 지우지 못해도 다음 실행 때 서버가 다시 거절한다.
      }
      if (mounted && _isAccountRestricted(error)) {
        ref
            .read(sessionEndProvider.notifier)
            .report(SessionEndReason.restricted);
      }
      return AppRoutes.login;
    } on Object {
      return null;
    }

    if (!mounted) return null;
    // 시작 화면이 떠 있는 동안 홈을 미리 불러와 넘어가자마자 보이게 한다.
    ref
      ..read(homeViewModelProvider)
      ..read(unreadNotificationCountProvider);

    final startFcmRegistration = ref.read(startFcmRegistrationProvider);
    await ref
        .read(checkInitialNotificationProvider)()
        .timeout(_initialNotificationTimeout, onTimeout: () {});
    // 권한 확인과 토큰 등록은 오래 걸릴 수 있어 화면을 붙잡지 않는다.
    unawaited(startFcmRegistration());
    return AppRoutes.home;
  }

  /// 서버가 이 로그인을 받아 주지 않겠다고 답했는지. 연결 문제나 서버 오류와 구분한다.
  static bool _isRejected(DioException error) =>
      const {400, 401, 403, 422}.contains(error.response?.statusCode);

  static bool _isAccountRestricted(DioException error) =>
      NetworkException.fromDioException(error).code == 'ACCOUNT_RESTRICTED';

  /// 소개를 봤는지. 읽지 못하면 소개를 한 번 더 보여 줄 뿐이라 멈추지 않는다.
  Future<bool> _isIntroComplete() async {
    try {
      return await OnboardingIntroPreferences.isComplete();
    } on Object {
      return false;
    }
  }

  Future<void> _markIntroComplete() async {
    try {
      await OnboardingIntroPreferences.markComplete();
    } on Object {
      // 저장하지 못해도 로그인 확인은 이어 간다.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _SplashContent(
        footer: _checkFailed
            ? _CheckFailedNotice(isRetrying: _isRetrying, onRetry: _retry)
            : null,
      ),
    );
  }
}

/// 로그인 상태를 확인하지 못했을 때 화면 아래에 두는 안내와 버튼.
class _CheckFailedNotice extends StatelessWidget {
  const _CheckFailedNotice({required this.isRetrying, required this.onRetry});

  final bool isRetrying;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          liveRegion: true,
          child: DalmWordText(
            l10n.onboardingSplashCheckFailed,
            textAlign: TextAlign.center,
            style: DalmTypography.body.copyWith(
              height: 1.5,
              color: DalmColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 16),
        DalmButton(
          label: l10n.commonRetry,
          isLoading: isRetrying,
          onPressed: onRetry,
        ),
      ],
    );
  }
}

class _SplashContent extends StatelessWidget {
  const _SplashContent({this.footer});

  /// 있으면 화면 아래 한 줄 소개 대신 보여 준다.
  final Widget? footer;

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
              if (footer == null)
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
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    child:
                        footer ??
                        Opacity(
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
