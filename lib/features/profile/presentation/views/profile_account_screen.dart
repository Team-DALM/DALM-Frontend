import 'dart:async';

import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/app/session_end_sync.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/network/auth/session_end.dart';
import 'package:dalm/core/storage/token_storage_provider.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/core/widgets/dalm_dialog.dart';
import 'package:dalm/features/auth/data/providers/auth_data_providers.dart';
import 'package:dalm/features/postcard/data/postcard_draft_preferences.dart';
import 'package:dalm/features/profile/data/providers/profile_data_providers.dart';
import 'package:dalm/features/profile/domain/entities/profile_login_provider.dart';
import 'package:dalm/features/notification/presentation/providers/fcm_registration_providers.dart';
import 'package:dalm/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:dalm/features/profile/presentation/widgets/account/profile_account_menu.dart';
import 'package:dalm/features/profile/presentation/widgets/account/profile_login_card.dart';
import 'package:dalm/features/profile/presentation/widgets/shared/profile_identity_row.dart';
import 'package:dalm/features/profile/presentation/widgets/shared/profile_menu_tile.dart';
import 'package:dalm/l10n/l10n.dart';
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

  static const _kakaoUnlinkTimeout = Duration(seconds: 3);

  Future<void> _logout() async {
    if (_isLoggingOut || _isDeletingAccount) return;

    setState(() => _isLoggingOut = true);

    final left = await _leaveAccount(ref.read(authRepositoryProvider).logout);
    if (left || !mounted) return;

    setState(() => _isLoggingOut = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.profileAccountLogoutFailed)),
    );
  }

  Future<void> _confirmLogout() async {
    final l10n = context.l10n;
    final confirmed = await _showConfirmationDialog(
      title: l10n.profileAccountLogoutConfirmTitle,
      message: l10n.profileAccountLogoutConfirmMessage,
      confirmLabel: l10n.profileAccountLogout,
    );

    if (confirmed) await _logout();
  }

  Future<void> _confirmDeleteAccount() async {
    final l10n = context.l10n;
    final confirmed = await _showConfirmationDialog(
      title: l10n.profileAccountDeleteConfirmTitle,
      message: l10n.profileAccountDeleteConfirmMessage,
      confirmLabel: l10n.profileAccountDelete,
      emphasizeTitle: true,
    );

    if (confirmed) await _deleteAccount();
  }

  Future<void> _deleteAccount() async {
    if (_isDeletingAccount || _isLoggingOut) return;

    setState(() => _isDeletingAccount = true);

    final profileRepository = ref.read(profileRepositoryProvider);
    final tokenStorage = ref.read(tokenStorageProvider);
    final kakaoRepository = ref.read(kakaoAuthRepositoryProvider);
    // 탈퇴한 뒤에는 서버에 물어볼 수 없어 미리 봐 둔다. 확실하지 않으면 끊지 않는다.
    final usesKakao =
        ref.read(profileLoginProviderProvider).asData?.value ==
        ProfileLoginProvider.kakao;

    final left = await _leaveAccount(() async {
      await profileRepository.withdrawMyAccount();
      // 여기부터는 이미 탈퇴됐으므로, 무엇이 실패해도 탈퇴 실패로 보이지 않게 한다.
      await _bestEffort(tokenStorage.clearTokens);
      if (usesKakao) {
        await _bestEffort(
          () => kakaoRepository.unlink().timeout(_kakaoUnlinkTimeout),
        );
      }
    });
    if (left || !mounted) return;

    setState(() => _isDeletingAccount = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.profileAccountDeleteFailed)),
    );
  }

  /// 푸시를 끊고 [leave]를 마친 뒤 로그인 화면으로 보낸다.
  /// 실패하면 푸시를 되살리고 `false`를 돌려준다.
  ///
  /// 기다리는 동안 이 화면을 떠나도 끝까지 마치도록 쓸 것을 미리 잡아 둔다.
  Future<bool> _leaveAccount(Future<void> Function() leave) async {
    final router = GoRouter.of(context);
    final stopPush = ref.read(endFcmSessionProvider);
    final startPush = ref.read(startFcmRegistrationProvider);
    final dropSessionData = ref.read(dropSessionDataProvider);

    try {
      await ref.read(sessionEndProvider.notifier).leaveOnPurpose(() async {
        // Logout still works when the old server or Firebase is unavailable.
        await _bestEffort(stopPush);
        await leave();
        // 공용 기기에서 다음 사람에게 보이지 않게, 쓰던 엽서 글도 지운다.
        unawaited(PostcardDraftPreferences.clear());
        dropSessionData();
      });
    } catch (_) {
      unawaited(startPush());
      return false;
    }
    router.go(AppRoutes.login);
    return true;
  }

  Future<void> _bestEffort(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      // 실패해도 나가는 흐름을 막지 않는다.
    }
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
            label: dialogContext.l10n.commonCancel,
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
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: l10n.profileAccountTitle,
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
            ProfileSectionLabel(l10n.profileAccountLoginInfoSection),
            loginProviderState.when(
              data: (provider) => ProfileLoginCard(provider: provider),
              loading: () => const ProfileLoginCardSkeleton(),
              error: (error, stackTrace) => TextButton(
                onPressed: () => ref.invalidate(profileLoginProviderProvider),
                child: Text(l10n.profileAccountLoginInfoLoadFailedRetry),
              ),
            ),
            ProfileSectionLabel(l10n.profileAccountManageSection),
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
