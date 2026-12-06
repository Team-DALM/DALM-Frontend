import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/features/profile/presentation/widgets/shared/profile_menu_tile.dart';
import 'package:flutter/material.dart';

class ProfileAccountMenu extends StatelessWidget {
  const ProfileAccountMenu({
    super.key,
    required this.isLoggingOut,
    required this.isDeletingAccount,
    required this.onLogout,
    required this.onTermsTap,
    required this.onPrivacyPolicyTap,
    required this.onDeleteAccount,
    required this.appVersion,
  });

  final bool isLoggingOut;
  final bool isDeletingAccount;
  final VoidCallback onLogout;
  final VoidCallback onTermsTap;
  final VoidCallback onPrivacyPolicyTap;
  final VoidCallback onDeleteAccount;
  final String appVersion;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: DecoratedBox(
            decoration: const BoxDecoration(color: DalmColors.surfaceMuted),
            child: Column(
              children: [
                ProfileMenuTile(label: '앱 정보', caption: appVersion),
                const ProfileMenuDivider(),
                ProfileMenuTile(label: '이용약관', onTap: onTermsTap),
                const ProfileMenuDivider(),
                ProfileMenuTile(label: '개인정보 처리방침', onTap: onPrivacyPolicyTap),
                const ProfileMenuDivider(),
                ProfileMenuTile(
                  label: isLoggingOut ? '로그아웃 중...' : '로그아웃',
                  onTap: isLoggingOut ? null : onLogout,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: DecoratedBox(
            decoration: const BoxDecoration(color: DalmColors.surfaceMuted),
            child: ProfileMenuTile(
              label: isDeletingAccount ? '탈퇴 처리 중...' : '회원 탈퇴',
              caption: '모든 사진·매칭·엽서가 영구적으로 삭제돼요.',
              labelColor: DalmColors.destructive,
              onTap: isDeletingAccount ? null : onDeleteAccount,
            ),
          ),
        ),
      ],
    );
  }
}
