import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/features/profile/presentation/widgets/privacy/profile_privacy_menu.dart';
import 'package:dalm/features/profile/presentation/widgets/privacy/profile_privacy_toggle_card.dart';
import 'package:dalm/features/safety/presentation/routes/safety_routes.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ProfilePrivacyScreen extends StatelessWidget {
  const ProfilePrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: '개인정보 및 안전',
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
            const ProfilePrivacyInfoCard(
              title: '사진 촬영 정보 자동 제거',
              description: '날짜·기기·위치가 포함된 EXIF를 공유 전에 제거해요.',
              helperText: '상대에게는 사진과 익명 번호만 보여요.',
            ),
            const ProfilePrivacyInfoCard(
              title: '서비스 개선을 위한 데이터 활용',
              description: '개인을 식별할 수 없도록 처리한 일부 데이터가 서비스 개선에 활용될 수 있어요.',
              helperText: '자세한 내용은 개인정보 처리방침에서 확인할 수 있어요.',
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
