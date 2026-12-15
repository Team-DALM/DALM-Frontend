import 'package:dalm/l10n/l10n.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/core/widgets/dalm_dialog.dart';
import 'package:flutter/material.dart';

class BlockUserDialog extends StatelessWidget {
  const BlockUserDialog({super.key, required this.onBlock});

  final VoidCallback onBlock;

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onBlock,
  }) {
    return showDialog<void>(
      context: context,
      barrierColor: DalmColors.overlay,
      builder: (context) => BlockUserDialog(onBlock: onBlock),
    );
  }

  void _block(BuildContext context) {
    Navigator.of(context).pop();
    onBlock();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DalmDialogFrame(
      title: l10n.safetyBlockDialogTitle,
      message: l10n.safetyBlockDialogMessage,
      actions: [
        DalmDialogButton(
          label: l10n.safetyBlockDialogConfirm,
          variant: DalmDialogButtonVariant.destructive,
          onPressed: () => _block(context),
        ),
        DalmDialogButton(
          label: l10n.commonCancel,
          variant: DalmDialogButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      children: [
        DalmDialogNotes([
          l10n.safetyBlockDialogNoteUnknown,
          l10n.safetyBlockDialogNoteUnblock,
        ]),
      ],
    );
  }
}
