import 'package:dalm/features/safety/domain/entities/report.dart';
import 'package:dalm/features/safety/presentation/routes/safety_routes.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../core/widgets/dalm_dialog.dart';
import '../../../../core/widgets/dalm_sheet.dart';
import '../../domain/postcard_repository.dart';

enum _Management { thread, report, block }

/// 받은 엽서의 더보기. 신고와 차단은 받은 엽서에서만 한다.
///
/// [partnerId]를 모르면 차단 줄은, [onOpenThread]가 없으면 대화 보기 줄은 두지 않는다.
Future<void> openPostcardManagement(
  BuildContext context,
  WidgetRef ref, {
  required Postcard postcard,
  required String? partnerId,
  required VoidCallback onBlocked,
  VoidCallback? onOpenThread,
}) async {
  final l10n = context.l10n;
  final action = await showDalmSheet<_Management>(
    context,
    builder: (sheetContext) => DalmSheetFrame(
      title: l10n.postcardDetailManageTitle,
      children: [
        const SizedBox(height: 14),
        const Divider(height: 1, color: DalmColors.border),
        if (onOpenThread != null)
          DalmSheetRow(
            title: l10n.postcardViewThread,
            description: l10n.postcardViewThreadDescription,
            onTap: () => Navigator.of(sheetContext).pop(_Management.thread),
          ),
        DalmSheetRow(
          title: l10n.postcardDetailReport,
          description: l10n.postcardDetailReportDescription,
          titleColor: DalmColors.destructive,
          onTap: () => Navigator.of(sheetContext).pop(_Management.report),
        ),
        if (partnerId != null)
          DalmSheetRow(
            title: l10n.matchManagementBlock,
            description: l10n.matchManagementBlockDescription,
            titleColor: DalmColors.destructive,
            onTap: () => Navigator.of(sheetContext).pop(_Management.block),
          ),
        const SizedBox(height: 20),
        DalmDialogButton(
          label: l10n.commonCancel,
          variant: DalmDialogButtonVariant.secondary,
          onPressed: () => Navigator.of(sheetContext).pop(),
        ),
      ],
    ),
  );
  if (!context.mounted) return;
  switch (action) {
    case _Management.thread:
      onOpenThread!();
    case _Management.report:
      await openSafetyReport(
        context,
        ref,
        targetType: ReportTargetType.postcard,
        targetId: postcard.id,
        preview: postcard.content,
      );
    case _Management.block:
      await openBlockUser(
        context,
        ref,
        userId: partnerId!,
        onBlocked: onBlocked,
      );
    case null:
  }
}
