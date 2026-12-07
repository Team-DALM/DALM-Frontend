import 'dart:async';

import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/config/app_config.dart';
import 'package:dalm/core/storage/token_storage_provider.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/features/auth/data/providers/auth_data_providers.dart';
import 'package:dalm/features/profile/data/providers/profile_data_providers.dart';
import 'package:dalm/features/notification/presentation/providers/fcm_registration_providers.dart';
import 'package:dalm/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:dalm/features/profile/presentation/widgets/account/profile_account_menu.dart';
import 'package:dalm/features/profile/presentation/widgets/account/profile_login_card.dart';
import 'package:dalm/features/profile/presentation/widgets/main/profile_traveler_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

final profileAppVersionProvider = FutureProvider<String>((ref) async {
  final packageInfo = await PackageInfo.fromPlatform();
  final buildNumber = packageInfo.buildNumber.trim();

  return buildNumber.isEmpty
      ? '버전 ${packageInfo.version}'
      : '버전 ${packageInfo.version} ($buildNumber)';
});

class ProfileAccountScreen extends ConsumerStatefulWidget {
  const ProfileAccountScreen({super.key});

  @override
  ConsumerState<ProfileAccountScreen> createState() =>
      _ProfileAccountScreenState();
}

class _ProfileAccountScreenState extends ConsumerState<ProfileAccountScreen> {
  bool _isLoggingOut = false;
  bool _isDeletingAccount = false;

  Future<void> _logout() async {
    if (_isLoggingOut || _isDeletingAccount) return;

    setState(() => _isLoggingOut = true);

    try {
      await _stopPush();
      if (!mounted) return;
      await ref.read(authRepositoryProvider).logout();

      _leaveAccount();
    } catch (_) {
      if (!mounted) return;

      unawaited(ref.read(startFcmRegistrationProvider)());
      setState(() => _isLoggingOut = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('로그아웃에 실패했어요. 다시 시도해 주세요.')));
    }
  }

  Future<void> _confirmLogout() async {
    final confirmed = await _showConfirmationDialog(
      title: '로그아웃할까요?',
      message: '다시 이용하려면 로그인이 필요해요.',
      confirmLabel: '로그아웃',
    );

    if (confirmed) await _logout();
  }

  Future<void> _confirmDeleteAccount() async {
    final confirmed = await _showConfirmationDialog(
      title: '정말 탈퇴할까요?',
      message: '모든 사진·매칭·엽서가 영구적으로 삭제되며 복구할 수 없어요.',
      confirmLabel: '회원 탈퇴',
      emphasizeTitle: true,
    );

    if (confirmed) await _deleteAccount();
  }

  Future<void> _deleteAccount() async {
    if (_isDeletingAccount || _isLoggingOut) return;

    setState(() => _isDeletingAccount = true);

    try {
      await _stopPush();
      if (!mounted) return;
      await ref.read(profileRepositoryProvider).withdrawMyAccount();
      await ref.read(tokenStorageProvider).clearTokens();

      _leaveAccount();
    } catch (_) {
      if (!mounted) return;

      unawaited(ref.read(startFcmRegistrationProvider)());
      setState(() => _isDeletingAccount = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('회원 탈퇴에 실패했어요. 다시 시도해 주세요.')),
      );
    }
  }

  Future<void> _stopPush() async {
    try {
      await ref.read(endFcmSessionProvider)();
    } catch (_) {
      // Logout still works when the old server or Firebase is unavailable.
    }
  }

  void _leaveAccount() {
    if (!mounted) return;
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    ref.read(accountSessionProvider.notifier).reset();
    context.go(AppRoutes.login);
  }

  Future<bool> _showConfirmationDialog({
    required String title,
    required String message,
    required String confirmLabel,
    bool emphasizeTitle = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(28, 30, 28, 22),
            decoration: BoxDecoration(
              color: DalmColors.surfaceMuted,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: DalmTypography.bodyBold.copyWith(
                    color: emphasizeTitle
                        ? DalmColors.destructive
                        : DalmColors.textPrimary,
                    fontSize: emphasizeTitle ? 21 : 18,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  message,
                  style: DalmTypography.body.copyWith(
                    color: DalmColors.textSecondary,
                    fontSize: 13,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton(
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                    style: FilledButton.styleFrom(
                      backgroundColor: DalmColors.destructive,
                      foregroundColor: DalmColors.textInverse,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    child: Text(
                      confirmLabel,
                      style: DalmTypography.bodyBold.copyWith(fontSize: 15),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: DalmColors.textWarm,
                      side: const BorderSide(color: DalmColors.warmBorder),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    child: Text(
                      '취소',
                      style: DalmTypography.bodyBold.copyWith(fontSize: 15),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    return result ?? false;
  }

  Future<void> _openTerms() async {
    final opened = await launchUrl(
      AppConfig.termsOfServiceUri,
      mode: LaunchMode.inAppBrowserView,
    );

    if (!opened && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('이용약관을 열지 못했어요.')));
    }
  }

  Future<void> _openPrivacyPolicy() async {
    final opened = await launchUrl(
      AppConfig.privacyPolicyUri,
      mode: LaunchMode.inAppBrowserView,
    );

    if (!opened && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('개인정보 처리방침을 열지 못했어요.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(profileViewModelProvider);
    final loginProviderState = ref.watch(profileLoginProviderProvider);
    final appVersion = ref.watch(profileAppVersionProvider);

    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: '계정 관리',
        showBackButton: true,
        dividerIndent: 20,
        titleStyle: DalmTypography.bodyBold.copyWith(
          color: DalmColors.textPrimary,
          fontSize: 14,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            profileState.when(
              data: (profile) => ProfileTravelerCard(
                nickname: profile.nickname,
                recordSince: _formatRecordSince(profile.createdAt),
                showChevron: false,
              ),
              loading: () => const ProfileTravelerCard(
                nickname: '',
                recordSince: '',
                isLoading: true,
                showChevron: false,
              ),
              error: (error, stackTrace) => const ProfileTravelerCard(
                nickname: '프로필을 불러오지 못했어요.',
                recordSince: '화면을 새로고침하여 다시 시도해 주세요.',
                showChevron: false,
              ),
            ),
            const SizedBox(height: 26),
            const _SectionLabel('로그인 정보'),
            const SizedBox(height: 14),
            loginProviderState.when(
              data: (provider) => ProfileLoginCard(provider: provider),
              loading: () => const ProfileLoginCardSkeleton(),
              error: (error, stackTrace) => TextButton(
                onPressed: () => ref.invalidate(profileLoginProviderProvider),
                child: const Text('로그인 정보를 불러오지 못했어요. 다시 시도'),
              ),
            ),
            const SizedBox(height: 32),
            const _SectionLabel('앱 설정'),
            const SizedBox(height: 14),
            ProfileAccountMenu(
              isLoggingOut: _isLoggingOut,
              isDeletingAccount: _isDeletingAccount,
              onLogout: _confirmLogout,
              onTermsTap: _openTerms,
              onPrivacyPolicyTap: _openPrivacyPolicy,
              onDeleteAccount: _confirmDeleteAccount,
              appVersion: appVersion.when(
                data: (version) => version,
                loading: () => '버전 확인 중...',
                error: (error, stackTrace) => '버전을 확인하지 못했어요.',
              ),
            ),
            const SizedBox(height: 38),
            Center(
              child: Text(
                '탈퇴 후 삭제된 기록은 복구할 수 없어요.',
                style: DalmTypography.caption.copyWith(
                  color: DalmColors.textSecondary,
                  fontSize: 9,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatRecordSince(DateTime createdAt) {
    final localDate = createdAt.toLocal();
    return '${localDate.year}년 ${localDate.month}월부터 기록 중';
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: DalmTypography.caption.copyWith(
        color: DalmColors.textWarm,
        fontSize: 10,
      ),
    );
  }
}
