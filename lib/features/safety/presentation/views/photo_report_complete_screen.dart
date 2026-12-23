import 'package:dalm/l10n/l10n.dart';
import 'package:dalm/core/widgets/dalm_fixed_actions.dart';
import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/core/widgets/dalm_button.dart';
import 'package:dalm/core/widgets/dalm_word_text.dart';
import 'package:dalm/features/safety/presentation/routes/safety_routes.dart';
import 'package:dalm/features/safety/presentation/widgets/report_result_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class PhotoReportCompleteScreen extends ConsumerWidget {
  const PhotoReportCompleteScreen({
    super.key,
    required this.reportId,
    required this.partnerUserId,
    this.processingTime,
  });

  final String reportId;

  /// 없으면 차단 버튼을 빼고 돌아가기만 남긴다.
  final String? partnerUserId;

  /// 비워 두면 기본 안내("최대 24시간")를 화면 언어로 보여 준다.
  final String? processingTime;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: l10n.safetyReportCompleteTitle,
        showBackButton: true,
      ),
      body: SafeArea(
        top: false,
        child: DalmFixedActions(
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.safetyReportCompleteHeadline,
                  style: DalmTypography.title.copyWith(
                    fontSize: 22,
                    height: 1.3,
                    color: DalmColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                DalmWordText(
                  l10n.safetyReportCompleteDescription,
                  style: DalmTypography.caption.copyWith(
                    color: DalmColors.textSecondary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 24),
                ReportResultCard(
                  reportId: reportId,
                  processingTime: processingTime,
                ),
              ],
            ),
          ),
          actions: [
            DalmButton(
              label: l10n.commonBackToMoments,
              onPressed: () => context.go(AppRoutes.moments),
            ),
            if (partnerUserId case final userId?) ...[
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => openBlockUser(context, ref, userId: userId),
                child: Text(
                  l10n.safetyReportCompleteBlockToo,
                  style: DalmTypography.body.copyWith(
                    color: DalmColors.destructive,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
