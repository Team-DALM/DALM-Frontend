import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/core/widgets/dalm_dialog.dart';
import 'package:dalm/core/widgets/dalm_sheet.dart';
import 'package:flutter/material.dart';

Future<void> showMatchManagementBottomSheet(
  BuildContext context, {
  required VoidCallback onHide,
  required VoidCallback onReport,
  VoidCallback? onReportUser,
  required VoidCallback onBlock,
}) {
  return showDalmSheet<void>(
    context,
    builder: (context) => MatchManagementBottomSheet(
      onHide: onHide,
      onReport: onReport,
      onReportUser: onReportUser,
      onBlock: onBlock,
    ),
  );
}

class MatchManagementBottomSheet extends StatelessWidget {
  const MatchManagementBottomSheet({
    super.key,
    required this.onHide,
    required this.onReport,
    this.onReportUser,
    required this.onBlock,
  });

  final VoidCallback onHide;
  final VoidCallback onReport;
  final VoidCallback? onReportUser;
  final VoidCallback onBlock;

  void _closeThen(BuildContext context, VoidCallback action) {
    Navigator.of(context).pop();
    action();
  }

  @override
  Widget build(BuildContext context) {
    return DalmSheetFrame(
      title: '이 평범한 순간 관리',
      children: [
        const SizedBox(height: 14),
        const Divider(height: 1, color: DalmColors.border),
        DalmSheetRow(
          key: const Key('hideMatch'),
          title: '이 순간 숨기기',
          description: '목록에서 숨기며 언제든 다시 표시할 수 있어요.',
          onTap: () => _closeThen(context, onHide),
        ),
        DalmSheetRow(
          key: const Key('reportMatchPhoto'),
          title: '사진 신고하기',
          description: '문제되는 사진과 신고 사유를 확인해요.',
          titleColor: DalmColors.destructive,
          onTap: () => _closeThen(context, onReport),
        ),
        if (onReportUser case final reportUser?)
          DalmSheetRow(
            title: '사용자 신고',
            description: '신고가 접수되면 상대도 함께 차단돼요.',
            titleColor: DalmColors.destructive,
            onTap: () => _closeThen(context, reportUser),
          ),
        DalmSheetRow(
          key: const Key('blockMatchUser'),
          title: '익명 사용자 차단',
          description: '서로의 사진이 다시 매칭되지 않아요.',
          titleColor: DalmColors.destructive,
          onTap: () => _closeThen(context, onBlock),
        ),
        const SizedBox(height: 20),
        DalmDialogButton(
          label: '취소',
          variant: DalmDialogButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
