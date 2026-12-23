import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/config/app_config.dart';
import 'package:dalm/core/config/support_email.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/features/profile/presentation/widgets/shared/profile_menu_tile.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// 앱 버전 번호('1.2.0' 또는 '1.2.0 (34)'). 화면 언어에 맞는 머리말은 화면에서 붙인다.
final profileAppVersionProvider = FutureProvider<String>((ref) async {
  final packageInfo = await PackageInfo.fromPlatform();
  final buildNumber = packageInfo.buildNumber.trim();

  return buildNumber.isEmpty
      ? packageInfo.version
      : '${packageInfo.version} ($buildNumber)';
});

/// 앱 버전, 문의, 약관. 계정과 상관없는 정보라 계정 화면과 따로 둔다.
class ProfileAppInfoScreen extends ConsumerWidget {
  const ProfileAppInfoScreen({super.key});

  Future<void> _open(BuildContext context, Uri uri, String failure) async {
    final messenger = ScaffoldMessenger.of(context);
    final opened = await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
    if (!opened) {
      messenger.showSnackBar(SnackBar(content: Text(failure)));
    }
  }

  /// 메일 앱으로 문의를 쓰게 하고, 열 수 없으면 주소를 복사해 준다.
  Future<void> _contact(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    if (await openSupportEmail(subject: l10n.profileAppInfoContactSubject)) {
      return;
    }
    await Clipboard.setData(const ClipboardData(text: AppConfig.supportEmail));
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.safetyInquiryEmailAppUnavailable)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appVersion = ref.watch(profileAppVersionProvider);
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: l10n.profileAppInfoTitle,
        showBackButton: true,
        dividerIndent: 20,
        titleStyle: DalmTypography.bodyBold.copyWith(
          color: DalmColors.textPrimary,
          fontSize: 14,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        child: Column(
          children: [
            ProfileMenuTile(
              label: l10n.profileAppInfoVersionLabel,
              caption: appVersion.when(
                data: (version) => l10n.profileAppInfoVersion(version),
                loading: () => l10n.profileAppInfoVersionLoading,
                error: (error, stackTrace) => l10n.profileAppInfoVersionFailed,
              ),
            ),
            ProfileMenuTile(
              key: const Key('contact-tile'),
              label: l10n.profileAppInfoContact,
              caption: AppConfig.supportEmail,
              onTap: () => _contact(context),
            ),
            ProfileMenuTile(
              key: const Key('terms-tile'),
              label: l10n.profileAppInfoTerms,
              onTap: () => _open(
                context,
                AppConfig.termsOfServiceUri,
                l10n.profileAppInfoTermsOpenFailed,
              ),
            ),
            ProfileMenuTile(
              key: const Key('privacy-policy-tile'),
              label: l10n.commonPrivacyPolicy,
              onTap: () => _open(
                context,
                AppConfig.privacyPolicyUri,
                l10n.profileAppInfoPrivacyPolicyOpenFailed,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
