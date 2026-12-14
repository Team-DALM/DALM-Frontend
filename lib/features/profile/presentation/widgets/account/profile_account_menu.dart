import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/features/profile/presentation/widgets/shared/profile_menu_tile.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// 계정 화면의 메뉴. 로그아웃과 회원 탈퇴만 둔다.
class ProfileAccountMenu extends StatelessWidget {
  const ProfileAccountMenu({
    super.key,
    required this.isLoggingOut,
    required this.isDeletingAccount,
    required this.onLogout,
    required this.onDeleteAccount,
  });

  final bool isLoggingOut;
  final bool isDeletingAccount;
  final VoidCallback onLogout;
  final VoidCallback onDeleteAccount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        ProfileMenuTile(
          key: const Key('logout-tile'),
          label: isLoggingOut
              ? l10n.profileAccountLoggingOut
              : l10n.profileAccountLogout,
          onTap: isLoggingOut ? null : onLogout,
          showChevron: true,
        ),
        ProfileMenuTile(
          key: const Key('delete-account-tile'),
          label: isDeletingAccount
              ? l10n.profileAccountDeleting
              : l10n.profileAccountDelete,
          caption: l10n.profileAccountDeleteCaption,
          labelColor: DalmColors.destructive,
          onTap: isDeletingAccount ? null : onDeleteAccount,
          showChevron: true,
        ),
      ],
    );
  }
}
