import 'package:dalm/core/widgets/dalm_fixed_actions.dart';
import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/core/widgets/dalm_button.dart';
import 'package:dalm/features/safety/presentation/view_models/block_user_view_model.dart';
import 'package:dalm/features/safety/presentation/widgets/block_user_dialog.dart';
import 'package:dalm/features/safety/presentation/widgets/report_result_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class PhotoReportCompleteScreen extends ConsumerWidget {
  const PhotoReportCompleteScreen({
    super.key,
    required this.reportId,
    required this.partnerUserId,
    this.processingTime = '최대 24시간',
  });

  final String reportId;
  final String? partnerUserId;
  final String processingTime;

  Future<void> _blockUser(BuildContext context, WidgetRef ref) async {
    final userId = partnerUserId;
    if (userId == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('차단할 사용자 정보를 찾을 수 없어요.')));
      return;
    }

    final succeeded = await ref
        .read(blockUserViewModelProvider.notifier)
        .block(userId);

    if (!context.mounted) return;

    if (succeeded) {
      context.go(AppRoutes.moments);
      return;
    }

    final message =
        ref.read(blockUserViewModelProvider).errorMessage ?? '사용자를 차단하지 못했어요.';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(blockUserViewModelProvider);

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
        child: DalmFixedActions(
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '신고가 접수됐어요.',
                  style: DalmTypography.title.copyWith(
                    fontSize: 22,
                    height: 1.3,
                    color: DalmColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '사진은 바로 숨겨요. 운영팀이 내용을 확인할게요.',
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
              label: '순간들로 돌아가기',
              onPressed: () => context.go(AppRoutes.moments),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => BlockUserDialog.show(
                context,
                onBlock: () => _blockUser(context, ref),
              ),
              child: Text(
                '이 사용자도 차단하기',
                style: DalmTypography.body.copyWith(
                  color: DalmColors.destructive,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
