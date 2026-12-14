import 'package:dalm/core/widgets/dalm_fixed_actions.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_app_bar.dart';
import '../../../../core/widgets/dalm_button.dart';
import '../../../../core/widgets/dalm_status_mark.dart';
import '../../domain/entities/moment_management.dart';

class MomentDeletedPage extends StatelessWidget {
  const MomentDeletedPage({
    super.key,
    required this.result,
    required this.onReturnToMoments,
  });
  final MomentDeletionResult result;
  final VoidCallback onReturnToMoments;

  @override
  Widget build(BuildContext context) {
    final nextRecord = switch (result.canRegisterToday) {
      true => '오늘 등록 가능',
      false => '오늘 등록 불가',
      null => '오늘 화면에서 확인',
    };
    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: result.wasTodayPhoto ? '오늘의 기록' : '순간 관리',
        showBackButton: true,
        onBackPressed: onReturnToMoments,
      ),
      body: SafeArea(
        top: false,
        child: DalmFixedActions(
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 48, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(
                  child: DalmStatusMark(icon: Icons.hide_image_outlined),
                ),
                const SizedBox(height: 24),
                const Text(
                  '이 장면을 놓아주었어요.',
                  textAlign: TextAlign.center,
                  style: DalmTypography.serifHeadline,
                ),
                const SizedBox(height: 10),
                Text(
                  '사진을 지우고, 이 사진으로\n닮은 장면을 찾던 탐색도 멈췄어요.',
                  textAlign: TextAlign.center,
                  style: DalmTypography.body.copyWith(
                    fontSize: 15,
                    height: 1.6,
                    color: DalmColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 36),
                // 무엇이 바뀌었는지는 아이콘 없이 선으로 나눈 줄로만 적는다.
                const Divider(height: 1, color: DalmColors.border),
                _SummaryRow(
                  label: result.wasTodayPhoto ? '오늘의 사진' : '선택한 사진',
                  value: '삭제됨',
                  color: DalmColors.statusErrorForeground,
                ),
                const Divider(height: 1, color: DalmColors.border),
                const _SummaryRow(
                  label: '닮은 장면 탐색',
                  value: '중단됨',
                  color: DalmColors.textPrimary,
                ),
                const Divider(height: 1, color: DalmColors.border),
                _SummaryRow(
                  label: '다음 기록',
                  value: nextRecord,
                  color: DalmColors.textPrimary,
                ),
                const Divider(height: 1, color: DalmColors.border),
              ],
            ),
          ),
          actions: [
            DalmButton(label: '순간들로 돌아가기', onPressed: onReturnToMoments),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    required this.color,
  });
  final String label;
  final String value;
  final Color color;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: DalmTypography.body.copyWith(
              fontSize: 14,
              color: DalmColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: DalmTypography.body.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    ),
  );
}
