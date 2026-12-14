import 'dart:async';

import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/storage/token_storage_provider.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/core/widgets/dalm_dialog.dart';
import 'package:dalm/features/auth/data/providers/auth_data_providers.dart';
import 'package:dalm/features/profile/data/providers/profile_data_providers.dart';
import 'package:dalm/features/notification/presentation/providers/fcm_registration_providers.dart';
import 'package:dalm/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:dalm/features/profile/presentation/widgets/account/profile_account_menu.dart';
import 'package:dalm/features/profile/presentation/widgets/account/profile_login_card.dart';
import 'package:dalm/features/profile/presentation/widgets/shared/profile_identity_row.dart';
import 'package:dalm/features/profile/presentation/widgets/shared/profile_menu_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// 프로필을 눌러 들어오는 계정 화면. 로그인 정보, 로그아웃, 회원 탈퇴를 둔다.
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
      builder: (dialogContext) => DalmDialogFrame(
        title: title,
        titleColor: emphasizeTitle
            ? DalmColors.destructive
            : DalmColors.textPrimary,
        message: message,
        actions: [
          DalmDialogButton(
            label: confirmLabel,
            variant: DalmDialogButtonVariant.destructive,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
          DalmDialogButton(
            label: '취소',
            variant: DalmDialogButtonVariant.secondary,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(profileViewModelProvider);
    final loginProviderState = ref.watch(profileLoginProviderProvider);

    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: '계정',
        showBackButton: true,
        dividerIndent: 20,
        titleStyle: DalmTypography.bodyBold.copyWith(
          color: DalmColors.textPrimary,
          fontSize: 14,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 나 탭에서 누른 프로필 줄을 그대로 이어서 보여 준다.
            ProfileIdentityRow(
              nickname: profileState.value?.nickname,
              joinedAt: profileState.value?.createdAt,
              isLoading: profileState.isLoading && !profileState.hasValue,
            ),
            const ProfileSectionLabel('로그인 정보'),
            loginProviderState.when(
              data: (provider) => ProfileLoginCard(provider: provider),
              loading: () => const ProfileLoginCardSkeleton(),
              error: (error, stackTrace) => TextButton(
                onPressed: () => ref.invalidate(profileLoginProviderProvider),
                child: const Text('로그인 정보를 불러오지 못했어요. 다시 시도'),
              ),
            ),
            const ProfileSectionLabel('계정 관리'),
            ProfileAccountMenu(
              isLoggingOut: _isLoggingOut,
              isDeletingAccount: _isDeletingAccount,
              onLogout: _confirmLogout,
              onDeleteAccount: _confirmDeleteAccount,
            ),
          ],
        ),
      ),
    );
  }
}
