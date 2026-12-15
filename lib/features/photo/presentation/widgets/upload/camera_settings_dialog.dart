import 'package:dalm/core/widgets/dalm_dialog.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// 영구 거절된 카메라 권한의 설정 이동 다이얼로그
class CameraSettingsDialog extends StatelessWidget {
  const CameraSettingsDialog({super.key, required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onOpenSettings,
  }) {
    return showDialog<void>(
      context: context,
      builder: (context) =>
          CameraSettingsDialog(onOpenSettings: onOpenSettings),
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
      title: l10n.photoCameraSettingsTitle,
      message: l10n.photoCameraSettingsMessage,
      actions: [
        DalmDialogButton(
          label: l10n.photoCameraSettingsOpen,
          onPressed: () => _closeThen(context, onOpenSettings),
        ),
        DalmDialogButton(
          label: l10n.commonCancel,
          variant: DalmDialogButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
