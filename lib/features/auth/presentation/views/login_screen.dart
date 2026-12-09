import 'package:dalm/core/widgets/dalm_button.dart';
import 'package:dalm/core/widgets/dalm_fixed_actions.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/core/config/app_config.dart';
import 'package:dalm/core/widgets/dalm_overlapping_photos.dart';
import 'package:dalm/core/widgets/dalm_progress_indicator.dart';
import 'package:dalm/features/auth/presentation/widgets/login_apple_button.dart';
import 'package:dalm/features/auth/presentation/widgets/login_kakao_button.dart';
import 'package:dalm/features/auth/presentation/view_models/login_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({
    super.key,
    this.onApplePressed,
    this.onTermsPressed,
    this.onPrivacyPressed,
  });

  final VoidCallback? onApplePressed;
  final VoidCallback? onTermsPressed;
  final VoidCallback? onPrivacyPressed;

  Future<void> _loginWithApple(BuildContext context, WidgetRef ref) async {
    if (onApplePressed != null) {
      onApplePressed!();
      return;
    }

    final result = await ref
        .read(loginViewModelProvider.notifier)
        .loginWithApple();

    // 로그인 취소 시 안내 없이 기존 화면 유지
    if (!context.mounted || result == AppleLoginResult.cancelled) return;

    if (result == AppleLoginResult.authenticated) {
      // 로그인 성공 시 홈 화면으로 이동
      context.go(AppRoutes.home);
      return;
    }

    // 오류 종류에 맞는 안내 문구 표시
    final message = switch (result) {
      AppleLoginResult.retryableFailure => 'Apple 인증에 실패했어요. 다시 시도해주세요.',
      AppleLoginResult.temporarilyUnavailable =>
        'Apple 로그인 연결이 원활하지 않아요. 잠시 후 다시 시도해주세요.',
      AppleLoginResult.unavailable => '현재 Apple 로그인을 이용할 수 없어요.',
      AppleLoginResult.failed => 'Apple 로그인에 실패했어요. 다시 시도해주세요.',
      AppleLoginResult.authenticated || AppleLoginResult.cancelled => '',
    };

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _loginWithKakao(BuildContext context, WidgetRef ref) async {
    final result = await ref
        .read(loginViewModelProvider.notifier)
        .loginWithKakao();

    // 로그인 취소 시 안내 없이 기존 화면 유지
    if (!context.mounted || result == KakaoLoginResult.cancelled) return;

    if (result == KakaoLoginResult.authenticated) {
      // 로그인 성공 시 홈 화면으로 이동
      context.go(AppRoutes.home);
      return;
    }

    // 오류 종류에 맞는 안내 문구 표시
    final message = switch (result) {
      KakaoLoginResult.accountRestricted => '현재 이용이 제한된 계정이에요.',
      KakaoLoginResult.accountWithdrawn => '탈퇴 처리된 계정이에요.',
      KakaoLoginResult.failed => '카카오 로그인에 실패했어요. 다시 시도해주세요.',
      KakaoLoginResult.authenticated || KakaoLoginResult.cancelled => '',
    };

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openExternalLink(
    BuildContext context, {
    required Uri uri,
    VoidCallback? callback,
  }) async {
    if (callback != null) {
      callback();
      return;
    }

    try {
      // 앱을 유지한 채 인앱 브라우저로 약관 열기
      if (await launchUrl(uri, mode: LaunchMode.inAppBrowserView)) {
        return;
      }
    } on Exception {
      // 링크 열기 실패 시 공통 안내 표시
    }

    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('페이지를 열지 못했습니다.')));
  }

  Future<void> _confirmTermsAndLogin(
    BuildContext context,
    Future<void> Function() login,
  ) async {
    var agreedToTerms = false;
    var agreedToGeminiPhotoTransfer = false;
    final accepted = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setState) => SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('서비스 이용 동의', style: DalmTypography.serifHeadline),
                const SizedBox(height: 8),
                const Text('로그인 전에 이용약관과 개인정보 처리방침을 확인해 주세요.'),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('서비스 이용약관'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _openExternalLink(
                    sheetContext,
                    uri: AppConfig.termsOfServiceUri,
                    callback: onTermsPressed,
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('개인정보 처리방침'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _openExternalLink(
                    sheetContext,
                    uri: AppConfig.privacyPolicyUri,
                    callback: onPrivacyPressed,
                  ),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  checkboxShape: const CircleBorder(),
                  activeColor: DalmColors.accentAction,
                  checkColor: DalmColors.textPrimary,
                  title: const Text('[필수] 서비스 이용약관에 동의해요'),
                  value: agreedToTerms,
                  onChanged: (checked) {
                    setState(() => agreedToTerms = checked ?? false);
                  },
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  checkboxShape: const CircleBorder(),
                  activeColor: DalmColors.accentAction,
                  checkColor: DalmColors.textPrimary,
                  title: const Text(
                    '[필수] 사진을 Google Gemini로 보내 AI 제목과 매칭 설명을 만드는 데 동의해요',
                  ),
                  subtitle: const Text('개인정보 처리방침 6~8장'),
                  value: agreedToGeminiPhotoTransfer,
                  onChanged: (checked) {
                    setState(
                      () => agreedToGeminiPhotoTransfer = checked ?? false,
                    );
                  },
                ),
                const SizedBox(height: 16),
                DalmButton(
                  label: '동의하고 로그인',
                  variant: DalmButtonVariant.accent,
                  onPressed: agreedToTerms && agreedToGeminiPhotoTransfer
                      ? () => Navigator.of(sheetContext).pop(true)
                      : null,
                ),
                const SizedBox(height: 8),
                DalmButton(
                  label: '취소',
                  variant: DalmButtonVariant.secondary,
                  onPressed: () => Navigator.of(sheetContext).pop(false),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (accepted == true && context.mounted) await login();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoginLoading = ref.watch(loginViewModelProvider);
    // iOS 운영체제 확인
    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;

    return Scaffold(
      body: SafeArea(
        child: DalmFixedActions(
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 24, 28, 0),
                  child: _LoginHeader(),
                ),
                const SizedBox(height: 51),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Text(
                    '당신의 하루가\n나란해질 준비를 해요.',
                    style: DalmTypography.serifHeadline.copyWith(
                      fontSize: 27,
                      color: DalmColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 46),
                const Center(
                  child: SizedBox(
                    width: 350,
                    height: 336,
                    child: DalmOverlappingPhotos(
                      firstImage: AssetImage(
                        'assets/images/onboarding_bridge.jpg',
                      ),
                      secondImage: AssetImage(
                        'assets/images/onboarding_river_bridge.jpg',
                      ),
                      photoWidth: 218,
                      photoHeight: 290,
                      horizontalOffset: 132,
                      verticalOffset: 46,
                      firstLabel: 'DAY 01',
                      secondLabel: 'WITHIN 07 DAYS',
                    ),
                  ),
                ),
                const SizedBox(height: 43),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: DalmProgressIndicator.daily(currentDay: 7),
                ),
              ],
            ),
          ),
          padding: const EdgeInsets.fromLTRB(0, 10, 0, 12),
          actions: [
            if (isIOS) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: LoginAppleButton(
                  isLoading: isLoginLoading,
                  onPressed: () => _confirmTermsAndLogin(
                    context,
                    () => _loginWithApple(context, ref),
                  ),
                ),
              ),
              const SizedBox(height: 11),
            ],
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: LoginKakaoButton(
                isLoading: isLoginLoading,
                onPressed: () => _confirmTermsAndLogin(
                  context,
                  () => _loginWithKakao(context, ref),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Center(
              child: _TermsConsentText(
                onTermsPressed: () => _openExternalLink(
                  context,
                  uri: AppConfig.termsOfServiceUri,
                  callback: onTermsPressed,
                ),
                onPrivacyPressed: () => _openExternalLink(
                  context,
                  uri: AppConfig.privacyPolicyUri,
                  callback: onPrivacyPressed,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _LoginHeader extends StatelessWidget {
  const _LoginHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'DALM',
          style: DalmTypography.caption.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: DalmColors.textPrimary,
          ),
        ),
        const SizedBox(width: 44, child: _ParallelLines()),
      ],
    );
  }
}

class _ParallelLines extends StatelessWidget {
  const _ParallelLines();

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SizedBox(
          width: 44,
          height: 1,
          child: ColoredBox(color: DalmColors.secondaryAction),
        ),
        SizedBox(height: 6),
        SizedBox(
          width: 36,
          height: 1,
          child: ColoredBox(color: DalmColors.emotionalAccent),
        ),
      ],
    );
  }
}

class _TermsConsentText extends StatelessWidget {
  const _TermsConsentText({
    required this.onTermsPressed,
    required this.onPrivacyPressed,
  });

  final VoidCallback onTermsPressed;
  final VoidCallback onPrivacyPressed;

  static final _textStyle = DalmTypography.caption.copyWith(
    fontSize: 9,
    height: 1.5,
    color: DalmColors.textSecondary,
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('로그인 전에 DALM의 ', style: _textStyle),
            _ConsentLink(
              label: '서비스 이용약관',
              onPressed: onTermsPressed,
              style: _textStyle,
            ),
            Text(' 및', style: _textStyle),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ConsentLink(
              label: '개인정보 처리방침',
              onPressed: onPrivacyPressed,
              style: _textStyle,
            ),
            Text('를 확인해 주세요.', style: _textStyle),
          ],
        ),
      ],
    );
  }
}

class _ConsentLink extends StatelessWidget {
  const _ConsentLink({
    required this.label,
    required this.onPressed,
    required this.style,
  });

  final String label;
  final VoidCallback onPressed;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      link: true,
      label: '$label 열기',
      child: InkWell(
        onTap: onPressed,
        child: Text(
          label,
          style: style.copyWith(
            decoration: TextDecoration.underline,
            decorationColor: DalmColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
