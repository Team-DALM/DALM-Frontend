import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/features/profile/presentation/widgets/privacy/profile_privacy_menu.dart';
import 'package:dalm/features/profile/presentation/widgets/privacy/profile_privacy_toggle_card.dart';
import 'package:dalm/features/safety/presentation/routes/safety_routes.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ProfilePrivacyScreen extends StatelessWidget {
  const ProfilePrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: l10n.profilePrivacyTitle,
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
          // 짧은 안내도 왼쪽 끝에서 시작하고 아래 줄이 화면 너비를 채우게 한다.
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProfilePrivacyInfoCard(
              title: l10n.profilePrivacyExifTitle,
              description: l10n.profilePrivacyExifDescription,
              helperText: l10n.profilePrivacyExifHelper,
            ),
            ProfilePrivacyInfoCard(
              title: l10n.profilePrivacyDataUseTitle,
              description: l10n.profilePrivacyDataUseDescription,
              helperText: l10n.profilePrivacyDataUseHelper,
            ),
            ProfilePrivacyMenu(
              onHiddenPostcardsTap: () {
                context.push(SafetyRouteLocations.hiddenPostcards);
              },
              onBlockedUsersTap: () {
                context.push(SafetyRouteLocations.blockedUsers);
              },
              onReportsTap: () {
                context.push(SafetyRouteLocations.reports);
              },
            ),
          ],
        ),
      ),
    );
  }
}
