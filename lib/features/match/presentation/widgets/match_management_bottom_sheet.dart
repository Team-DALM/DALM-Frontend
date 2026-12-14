import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/core/widgets/dalm_dialog.dart';
import 'package:dalm/core/widgets/dalm_sheet.dart';
import 'package:dalm/l10n/l10n.dart';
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
    final l10n = context.l10n;
    return DalmSheetFrame(
      title: l10n.matchManagementTitle,
      children: [
        const SizedBox(height: 14),
        const Divider(height: 1, color: DalmColors.border),
        DalmSheetRow(
          key: const Key('hideMatch'),
          title: l10n.matchManagementHide,
          description: l10n.matchManagementHideDescription,
          onTap: () => _closeThen(context, onHide),
        ),
        DalmSheetRow(
          key: const Key('reportMatchPhoto'),
          title: l10n.matchManagementReportPhoto,
          description: l10n.matchManagementReportPhotoDescription,
          titleColor: DalmColors.destructive,
          onTap: () => _closeThen(context, onReport),
        ),
        if (onReportUser case final reportUser?)
          DalmSheetRow(
            title: l10n.matchReportUser,
            description: l10n.commonReportAlsoBlocks,
            titleColor: DalmColors.destructive,
            onTap: () => _closeThen(context, reportUser),
          ),
        DalmSheetRow(
          key: const Key('blockMatchUser'),
          title: l10n.matchManagementBlock,
          description: l10n.matchManagementBlockDescription,
          titleColor: DalmColors.destructive,
          onTap: () => _closeThen(context, onBlock),
        ),
        const SizedBox(height: 20),
        DalmDialogButton(
          label: l10n.commonCancel,
          variant: DalmDialogButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
