import 'package:dalm/core/widgets/dalm_dialog.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// 카메라 권한 거절 후 재요청을 안내하는 다이얼로그
class CameraPermissionDialog extends StatelessWidget {
  const CameraPermissionDialog({
    super.key,
    required this.onAllow,
    required this.onDeny,
  });

  final VoidCallback onAllow;
  final VoidCallback onDeny;

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onAllow,
    required VoidCallback onDeny,
  }) {
    return showDialog<void>(
      context: context,
      builder: (context) =>
          CameraPermissionDialog(onAllow: onAllow, onDeny: onDeny),
    );
  }

  void _closeThen(BuildContext context, VoidCallback callback) {
    Navigator.of(context).pop();
    callback();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DalmDialogFrame(
      title: l10n.photoCameraPermissionTitle,
      message: l10n.photoCameraPermissionMessage,
      actions: [
        DalmDialogButton(
          label: l10n.photoCameraPermissionAllow,
          onPressed: () => _closeThen(context, onAllow),
        ),
        DalmDialogButton(
          label: l10n.photoCameraPermissionDeny,
          variant: DalmDialogButtonVariant.secondary,
          onPressed: () => _closeThen(context, onDeny),
        ),
      ],
      children: [
        DalmDialogNotes([l10n.photoCameraPermissionNote]),
      ],
    );
  }
}
