import 'package:dalm/core/widgets/dalm_wordmark.dart';
import 'package:dalm/core/widgets/dalm_dialog.dart';
import 'package:dalm/core/widgets/dalm_sheet.dart';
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
    final accepted = await showDalmSheet<bool>(
      context,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setState) => DalmSheetFrame(
          title: '서비스 이용 동의',
          message: '로그인 전에 이용약관과 개인정보 처리방침을 확인해 주세요.',
          children: [
            const SizedBox(height: 16),
            const Divider(height: 1, color: DalmColors.border),
            DalmSheetRow(
              title: '서비스 이용약관',
              onTap: () => _openExternalLink(
                sheetContext,
                uri: AppConfig.termsOfServiceUri,
                callback: onTermsPressed,
              ),
            ),
            DalmSheetRow(
              title: '개인정보 처리방침',
              onTap: () => _openExternalLink(
                sheetContext,
                uri: AppConfig.privacyPolicyUri,
                callback: onPrivacyPressed,
              ),
            ),
            _ConsentTile(
              title: '[필수] 서비스 이용약관에 동의해요',
              value: agreedToTerms,
              onChanged: (checked) => setState(() => agreedToTerms = checked),
            ),
            _ConsentTile(
              title: '[필수] 사진을 Google Gemini로 보내 AI 제목과 매칭 설명을 만드는 데 동의해요',
              subtitle: '개인정보 처리방침 6~8장',
              value: agreedToGeminiPhotoTransfer,
              onChanged: (checked) =>
                  setState(() => agreedToGeminiPhotoTransfer = checked),
            ),
            const SizedBox(height: 20),
            DalmDialogButton(
              label: '동의하고 로그인',
              onPressed: agreedToTerms && agreedToGeminiPhotoTransfer
                  ? () => Navigator.of(sheetContext).pop(true)
                  : null,
            ),
            const SizedBox(height: 8),
            DalmDialogButton(
              label: '취소',
              variant: DalmDialogButtonVariant.secondary,
              onPressed: () => Navigator.of(sheetContext).pop(false),
            ),
          ],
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

    // 약관 글 아래 누르는 여백(26)이 홈 표시줄 자리와 겹치게 해 버튼을 아래로 내린다.
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final actionsBottom = (bottomInset - 20).clamp(12.0, double.infinity);

    const photos = SizedBox(
      width: 350,
      height: 336,
      child: DalmOverlappingPhotos(
        firstImage: AssetImage('assets/images/onboarding_bridge.jpg'),
        secondImage: AssetImage('assets/images/onboarding_river_bridge.jpg'),
        photoWidth: 218,
        photoHeight: 290,
        horizontalOffset: 132,
        verticalOffset: 46,
        firstLabel: '오늘',
        secondLabel: '7일 안에',
      ),
    );
    const header = [
      Padding(
        padding: EdgeInsets.fromLTRB(20, 24, 20, 0),
        child: DalmWordmark(),
      ),
      SizedBox(height: 36),
    ];
    final headline = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        '당신의 하루가\n나란해질 준비를 해요.',
        style: DalmTypography.serifHeadline.copyWith(
          fontSize: 27,
          color: DalmColors.textPrimary,
        ),
      ),
    );
    const progress = Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: DalmProgressIndicator.daily(currentDay: 7),
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: DalmFixedActions(
          body: LayoutBuilder(
            builder: (context, constraints) {
              // 사진 두 장은 남는 높이에 맞춰 줄여, 진행선까지 버튼 위에 다 보이게 한다.
              // 아주 낮은 화면이나 큰 글씨에서는 원래 크기로 두고 스크롤한다.
              if (constraints.maxHeight < 520) {
                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ...header,
                      headline,
                      const SizedBox(height: 40),
                      const Center(child: photos),
                      const SizedBox(height: 32),
                      progress,
                      const SizedBox(height: 24),
                    ],
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...header,
                  headline,
                  const SizedBox(height: 20),
                  const Expanded(
                    child: Center(
                      child: FittedBox(fit: BoxFit.scaleDown, child: photos),
                    ),
                  ),
                  const SizedBox(height: 20),
                  progress,
                  const SizedBox(height: 20),
                ],
              );
            },
          ),
          padding: EdgeInsets.fromLTRB(20, 10, 20, actionsBottom),
          actions: [
            if (isIOS) ...[
              // Apple 버튼은 원래 모서리가 12라 DalmButton과 같다.
              LoginAppleButton(
                isLoading: isLoginLoading,
                onPressed: () => _confirmTermsAndLogin(
                  context,
                  () => _loginWithApple(context, ref),
                ),
              ),
              const SizedBox(height: 11),
            ],
            LoginKakaoButton(
              isLoading: isLoginLoading,
              onPressed: () => _confirmTermsAndLogin(
                context,
                () => _loginWithKakao(context, ref),
              ),
            ),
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
          ],
        ),
      ),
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
    fontSize: 12,
    height: 1.5,
    color: DalmColors.textSecondary,
  );

  /// 글줄 높이 18에 더해 누를 자리를 44로 맞추는 여백.
  static const _tapExtent = 26.0;

  @override
  Widget build(BuildContext context) {
    // 첫 줄은 위로, 둘째 줄은 아래로 누를 자리를 넓혀 두 줄 간격은 그대로 둔다.
    // 글씨를 크게 키우면 줄이 넘치지 않고 다음 줄로 넘어간다.
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            Text('로그인 전에 DALM의 ', style: _textStyle),
            _ConsentLink(
              label: '서비스 이용약관',
              onPressed: onTermsPressed,
              style: _textStyle,
              padding: const EdgeInsets.only(top: _tapExtent),
            ),
            Text(' 및', style: _textStyle),
          ],
        ),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.start,
          children: [
            _ConsentLink(
              label: '개인정보 처리방침',
              onPressed: onPrivacyPressed,
              style: _textStyle,
              padding: const EdgeInsets.only(bottom: _tapExtent),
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
    required this.padding,
  });

  final String label;
  final VoidCallback onPressed;
  final TextStyle style;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      link: true,
      label: '$label 열기',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Padding(
          padding: padding,
          // 링크는 진한 글씨와 밑줄로 둘레 글과 구분한다.
          child: Text(
            label,
            style: style.copyWith(
              color: DalmColors.textPrimary,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
              decorationColor: DalmColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

/// 동의 항목 한 줄. 다른 줄과 같은 글자 크기와 아래 줄을 쓴다.
class _ConsentTile extends StatelessWidget {
  const _ConsentTile({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: value,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: DalmColors.border)),
        ),
        child: InkWell(
          onTap: () => onChanged(!value),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 사진 신고 화면의 사유 고르기와 같은 동그라미.
                Container(
                  width: 20,
                  height: 20,
                  margin: const EdgeInsets.only(top: 1),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: value ? DalmColors.primaryAction : null,
                    border: value
                        ? null
                        : Border.all(color: DalmColors.warmBorder, width: 1.5),
                  ),
                  child: value
                      ? const Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: DalmColors.textInverse,
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: DalmTypography.body.copyWith(
                          fontSize: 15,
                          height: 1.4,
                          color: DalmColors.textPrimary,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle!,
                          style: DalmTypography.caption.copyWith(
                            color: DalmColors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
