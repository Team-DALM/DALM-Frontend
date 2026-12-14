import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/config/app_config.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/features/profile/presentation/widgets/shared/profile_menu_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

final profileAppVersionProvider = FutureProvider<String>((ref) async {
  final packageInfo = await PackageInfo.fromPlatform();
  final buildNumber = packageInfo.buildNumber.trim();

  return buildNumber.isEmpty
      ? '버전 ${packageInfo.version}'
      : '버전 ${packageInfo.version} ($buildNumber)';
});

/// 앱 버전과 약관. 계정과 상관없는 정보라 계정 화면과 따로 둔다.
class ProfileAppInfoScreen extends ConsumerWidget {
  const ProfileAppInfoScreen({super.key});

  Future<void> _open(BuildContext context, Uri uri, String name) async {
    final messenger = ScaffoldMessenger.of(context);
    final opened = await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
    if (!opened) {
      messenger.showSnackBar(SnackBar(content: Text('$name 열지 못했어요.')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appVersion = ref.watch(profileAppVersionProvider);

    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: '앱 정보',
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
              label: '앱 버전',
              caption: appVersion.when(
                data: (version) => version,
                loading: () => '버전 확인 중...',
                error: (error, stackTrace) => '버전을 확인하지 못했어요.',
              ),
            ),
            ProfileMenuTile(
              key: const Key('terms-tile'),
              label: '이용약관',
              onTap: () => _open(context, AppConfig.termsOfServiceUri, '이용약관을'),
            ),
            ProfileMenuTile(
              key: const Key('privacy-policy-tile'),
              label: '개인정보 처리방침',
              onTap: () =>
                  _open(context, AppConfig.privacyPolicyUri, '개인정보 처리방침을'),
            ),
          ],
        ),
      ),
    );
  }
}
