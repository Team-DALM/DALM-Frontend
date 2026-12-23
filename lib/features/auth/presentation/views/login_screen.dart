import 'package:dalm/core/widgets/dalm_wordmark.dart';
import 'package:dalm/core/widgets/dalm_dialog.dart';
import 'package:dalm/core/widgets/dalm_sheet.dart';
import 'package:dalm/core/widgets/dalm_fixed_actions.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/app/theme/dalm_line.dart';
import 'package:dalm/core/config/app_config.dart';
import 'package:dalm/core/widgets/dalm_overlapping_photos.dart';
import 'package:dalm/core/widgets/dalm_progress_indicator.dart';
import 'package:dalm/core/widgets/dalm_word_text.dart';
import 'package:dalm/features/auth/presentation/widgets/login_apple_button.dart';
import 'package:dalm/features/auth/presentation/widgets/login_kakao_button.dart';
import 'package:dalm/features/auth/presentation/view_models/login_view_model.dart';
import 'package:dalm/features/onboarding/domain/entities/onboarding_consents.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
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

  Future<void> _loginWithApple(
    BuildContext context,
    WidgetRef ref,
    OnboardingConsents consents,
  ) async {
    if (onApplePressed != null) {
      onApplePressed!();
      return;
    }

    final result = await ref
        .read(loginViewModelProvider.notifier)
        .loginWithApple(consents);

    // 로그인 취소 시 안내 없이 기존 화면 유지
    if (!context.mounted || result == AppleLoginResult.cancelled) return;

    if (result == AppleLoginResult.authenticated) {
      // 로그인 성공 시 홈 화면으로 이동
      context.go(AppRoutes.home);
      return;
    }

    // 오류 종류에 맞는 안내 문구 표시
    final l10n = context.l10n;
    final message = switch (result) {
      AppleLoginResult.retryableFailure => l10n.authLoginAppleAuthFailed,
      AppleLoginResult.temporarilyUnavailable =>
        l10n.authLoginAppleTemporarilyUnavailable,
      AppleLoginResult.unavailable => l10n.authLoginAppleUnavailable,
      AppleLoginResult.accountRestricted => l10n.authLoginAccountRestricted,
      AppleLoginResult.accountWithdrawn => l10n.authLoginAccountWithdrawn,
      AppleLoginResult.failed => l10n.authLoginAppleFailed,
      AppleLoginResult.authenticated || AppleLoginResult.cancelled => '',
    };

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: DalmWordText(message)));
  }

  Future<void> _loginWithKakao(
    BuildContext context,
    WidgetRef ref,
    OnboardingConsents consents,
  ) async {
    final result = await ref
        .read(loginViewModelProvider.notifier)
        .loginWithKakao(consents);

    // 로그인 취소 시 안내 없이 기존 화면 유지
    if (!context.mounted || result == KakaoLoginResult.cancelled) return;

    if (result == KakaoLoginResult.authenticated) {
      // 로그인 성공 시 홈 화면으로 이동
      context.go(AppRoutes.home);
      return;
    }

    // 오류 종류에 맞는 안내 문구 표시
    final l10n = context.l10n;
    final message = switch (result) {
      KakaoLoginResult.accountRestricted => l10n.authLoginAccountRestricted,
      KakaoLoginResult.accountWithdrawn => l10n.authLoginAccountWithdrawn,
      KakaoLoginResult.failed => l10n.authLoginKakaoFailed,
      KakaoLoginResult.authenticated || KakaoLoginResult.cancelled => '',
    };

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: DalmWordText(message)));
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

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: DalmWordText(context.l10n.authLoginLinkOpenFailed)),
    );
  }

  Future<void> _confirmTermsAndLogin(
    BuildContext context,
    Future<void> Function(OnboardingConsents consents) login,
  ) async {
    var confirmedAge14 = false;
    var agreedToTerms = false;
    var agreedToPrivacyPolicy = false;
    var agreedToGeminiPhotoTransfer = false;
    final consents = await showDalmSheet<OnboardingConsents>(
      context,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setState) => DalmSheetFrame(
          title: context.l10n.authLoginConsentSheetTitle,
          message: context.l10n.authLoginConsentSheetMessage,
          children: [
            const SizedBox(height: 16),
            const Divider(height: 1),
            _ConsentTile(
              title: context.l10n.authLoginConsentAge,
              value: confirmedAge14,
              onChanged: (checked) => setState(() => confirmedAge14 = checked),
            ),
            _ConsentTile(
              title: context.l10n.authLoginConsentTerms,
              value: agreedToTerms,
              onChanged: (checked) => setState(() => agreedToTerms = checked),
              documentLabel: context.l10n.authLoginTermsOfService,
              onOpenDocument: () => _openExternalLink(
                sheetContext,
                uri: AppConfig.termsOfServiceUri,
                callback: onTermsPressed,
              ),
            ),
            _ConsentTile(
              title: context.l10n.authLoginConsentPrivacy,
              value: agreedToPrivacyPolicy,
              onChanged: (checked) =>
                  setState(() => agreedToPrivacyPolicy = checked),
              documentLabel: context.l10n.commonPrivacyPolicy,
              onOpenDocument: () => _openExternalLink(
                sheetContext,
                uri: AppConfig.privacyPolicyUri,
                callback: onPrivacyPressed,
              ),
            ),
            _ConsentTile(
              title: context.l10n.authLoginConsentGemini,
              subtitle: context.l10n.authLoginConsentGeminiReference,
              value: agreedToGeminiPhotoTransfer,
              onChanged: (checked) =>
                  setState(() => agreedToGeminiPhotoTransfer = checked),
            ),
            const SizedBox(height: 20),
            DalmDialogButton(
              label: context.l10n.authLoginAgreeAndLogin,
              onPressed:
                  confirmedAge14 &&
                      agreedToTerms &&
                      agreedToPrivacyPolicy &&
                      agreedToGeminiPhotoTransfer
                  ? () => Navigator.of(sheetContext).pop(
                      OnboardingConsents(
                        age14Confirmed: confirmedAge14,
                        serviceTermsAgreed: agreedToTerms,
                        privacyPolicyAgreed: agreedToPrivacyPolicy,
                      ),
                    )
                  : null,
            ),
            const SizedBox(height: 8),
            DalmDialogButton(
              label: context.l10n.commonCancel,
              variant: DalmDialogButtonVariant.secondary,
              onPressed: () => Navigator.of(sheetContext).pop(),
            ),
          ],
        ),
      ),
    );

    if (consents != null && context.mounted) await login(consents);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoginLoading = ref.watch(loginViewModelProvider);
    // iOS 운영체제 확인
    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;

    // 약관 글 아래 누르는 여백(26)이 홈 표시줄 자리와 겹치게 해 버튼을 아래로 내린다.
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final actionsBottom = (bottomInset - 20).clamp(12.0, double.infinity);

    final l10n = context.l10n;
    final photos = SizedBox(
      width: 350,
      height: 336,
      child: DalmOverlappingPhotos(
        firstImage: const AssetImage('assets/images/onboarding_bridge.jpg'),
        secondImage: const AssetImage(
          'assets/images/onboarding_river_bridge.jpg',
        ),
        photoWidth: 218,
        photoHeight: 290,
        horizontalOffset: 132,
        verticalOffset: 46,
        firstLabel: l10n.commonToday,
        secondLabel: l10n.authLoginPhotoLabelWithinSevenDays,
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
      child: DalmWordText(
        l10n.authLoginHeadline,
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
                      Center(child: photos),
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
                  Expanded(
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
                  (consents) => _loginWithApple(context, ref, consents),
                ),
              ),
              const SizedBox(height: 11),
            ],
            LoginKakaoButton(
              isLoading: isLoginLoading,
              onPressed: () => _confirmTermsAndLogin(
                context,
                (consents) => _loginWithKakao(context, ref, consents),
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
    //
    // 문장은 언어마다 어순이 달라 한 문구로 두고, 링크 자리만 표시해 받아 나눈다.
    final l10n = context.l10n;
    final lines = l10n
        .authLoginConsentSentence(_termsMark, _privacyMark)
        .split('\n');
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, line) in lines.indexed)
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: index == 0
                ? WrapCrossAlignment.end
                : WrapCrossAlignment.start,
            children: [
              for (final part in _splitLinks(line))
                if (part == _termsMark)
                  _ConsentLink(
                    label: l10n.authLoginTermsOfService,
                    onPressed: onTermsPressed,
                    style: _textStyle,
                    padding: _linkPadding(index),
                  )
                else if (part == _privacyMark)
                  _ConsentLink(
                    label: l10n.commonPrivacyPolicy,
                    onPressed: onPrivacyPressed,
                    style: _textStyle,
                    padding: _linkPadding(index),
                  )
                else if (line.contains(_termsMark) ||
                    line.contains(_privacyMark))
                  Text(part, style: _textStyle)
                else
                  // 링크가 없는 줄도 같은 여백을 둬 위아래 간격을 지킨다.
                  Padding(
                    padding: _linkPadding(index),
                    child: Text(part, style: _textStyle),
                  ),
            ],
          ),
      ],
    );
  }

  /// 문구 안에서 링크가 들어갈 자리를 나타내는 표시. 화면에는 나오지 않는다.
  static const _termsMark = '\u{E000}';
  static const _privacyMark = '\u{E001}';

  static EdgeInsets _linkPadding(int lineIndex) => lineIndex == 0
      ? const EdgeInsets.only(top: _tapExtent)
      : const EdgeInsets.only(bottom: _tapExtent);

  /// 한 줄을 글과 링크 자리로 나눈다. 빈 글 조각은 버린다.
  static List<String> _splitLinks(String line) {
    final parts = <String>[];
    var start = 0;
    for (var i = 0; i < line.length; i++) {
      final char = line[i];
      if (char != _termsMark && char != _privacyMark) continue;
      if (i > start) parts.add(line.substring(start, i));
      parts.add(char);
      start = i + 1;
    }
    if (start < line.length) parts.add(line.substring(start));
    return parts;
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
      label: context.l10n.authLoginOpenLink(label),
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
/// 읽어 볼 문서가 있으면 오른쪽 끝 화살표로 연다.
class _ConsentTile extends StatelessWidget {
  const _ConsentTile({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.documentLabel,
    this.onOpenDocument,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  /// 화살표로 여는 문서 이름. 화면 낭독이 읽는다.
  final String? documentLabel;
  final VoidCallback? onOpenDocument;

  @override
  Widget build(BuildContext context) {
    final agreement = Semantics(
      checked: value,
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
                        CupertinoIcons.checkmark_alt,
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
                    DalmWordText(
                      title,
                      style: DalmTypography.body.copyWith(
                        fontSize: 15,
                        height: 1.4,
                        color: DalmColors.textPrimary,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      DalmWordText(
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
    );

    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: const BoxDecoration(border: DalmLine.bottom),
      child: onOpenDocument == null
          ? agreement
          : Row(
              children: [
                Expanded(child: agreement),
                IconButton(
                  tooltip: context.l10n.authLoginOpenLink(documentLabel ?? ''),
                  onPressed: onOpenDocument,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 44,
                    height: 48,
                  ),
                  alignment: Alignment.centerRight,
                  icon: const Icon(
                    CupertinoIcons.chevron_right,
                    size: 15,
                    color: DalmColors.textSecondary,
                  ),
                ),
              ],
            ),
    );
  }
}
