import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/features/profile/presentation/widgets/shared/profile_menu_tile.dart';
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
    return Column(
      children: [
        ProfileMenuTile(
          key: const Key('logout-tile'),
          label: isLoggingOut ? '로그아웃 중...' : '로그아웃',
          onTap: isLoggingOut ? null : onLogout,
          showChevron: true,
        ),
        ProfileMenuTile(
          key: const Key('delete-account-tile'),
          label: isDeletingAccount ? '탈퇴 처리 중...' : '회원 탈퇴',
          caption: '모든 사진·매칭·엽서가 영구적으로 삭제되고 복구할 수 없어요.',
          labelColor: DalmColors.destructive,
          onTap: isDeletingAccount ? null : onDeleteAccount,
          showChevron: true,
        ),
      ],
    );
  }
}
