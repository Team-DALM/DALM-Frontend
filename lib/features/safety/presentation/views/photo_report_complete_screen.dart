import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/core/widgets/dalm_button.dart';
import 'package:dalm/features/safety/presentation/widgets/block_user_dialog.dart';
import 'package:dalm/features/safety/presentation/widgets/report_result_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class PhotoReportCompleteScreen extends StatelessWidget {
  const PhotoReportCompleteScreen({
    super.key,
    required this.reportId,
    this.processingTime = '최대 24시간',
    this.onBlockUser,
  });

  final String reportId;
  final String processingTime;
  final VoidCallback? onBlockUser;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: const DalmAppBar(
        title: '신고 완료',
        showBackButton: true,
        leadingWidth: 44,
        dividerIndent: 20,
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 42, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Image.asset(
                'assets/icons/photo_analysis_success.png',
                width: 70,
                height: 70,
              ),
              const SizedBox(height: 20),
              Text(
                '신고가 접수됐어요.',
                textAlign: TextAlign.center,
                style: DalmTypography.serifHeadline.copyWith(
                  fontSize: 22,
                  color: DalmColors.textInk,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '사진은 바로 숨겨요. 운영팀이 내용을 확인할게요.',
                textAlign: TextAlign.center,
                style: DalmTypography.caption.copyWith(
                  fontSize: 9,
                  color: DalmColors.textSecondary,
                ),
              ),
              const SizedBox(height: 42),
              ReportResultCard(
                reportId: reportId,
                processingTime: processingTime,
              ),
              const SizedBox(height: 34),
              DalmButton(
                label: '순간들로 돌아가기',
                onPressed: () => context.go(AppRoutes.moments),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => BlockUserDialog.show(
                  context,
                  onBlock: onBlockUser ?? () {},
                ),
                child: Text(
                  '이 사용자도 차단하기',
                  style: DalmTypography.caption.copyWith(
                    fontSize: 11,
                    color: DalmColors.destructive,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
