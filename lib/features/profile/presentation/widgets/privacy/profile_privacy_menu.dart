import 'package:dalm/features/profile/presentation/widgets/shared/profile_menu_tile.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

class ProfilePrivacyMenu extends StatelessWidget {
  const ProfilePrivacyMenu({
    super.key,
    required this.onHiddenPostcardsTap,
    required this.onBlockedUsersTap,
    required this.onReportsTap,
  });

  final VoidCallback onHiddenPostcardsTap;
  final VoidCallback onBlockedUsersTap;
  final VoidCallback onReportsTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        ProfileMenuTile(
          label: l10n.profilePrivacyMenuHiddenPostcards,
          caption: l10n.profilePrivacyMenuHiddenPostcardsCaption,
          onTap: onHiddenPostcardsTap,
        ),
        ProfileMenuTile(
          label: l10n.profilePrivacyMenuBlockedUsers,
          caption: l10n.profilePrivacyMenuBlockedUsersCaption,
          onTap: onBlockedUsersTap,
        ),
        ProfileMenuTile(
          label: l10n.profilePrivacyMenuReports,
          caption: l10n.profilePrivacyMenuReportsCaption,
          onTap: onReportsTap,
        ),
      ],
    );
  }
}
