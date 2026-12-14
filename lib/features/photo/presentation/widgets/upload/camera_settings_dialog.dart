import 'package:dalm/core/widgets/dalm_dialog.dart';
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
    return DalmDialogFrame(
      title: '설정에서 카메라를 허용해 주세요',
      message: '카메라 권한이 꺼져 있어요. 앱 설정에서 카메라 권한을 켜면 촬영할 수 있어요.',
      actions: [
        DalmDialogButton(
          label: '설정 열기',
          onPressed: () => _closeThen(context, onOpenSettings),
        ),
        DalmDialogButton(
          label: '취소',
          variant: DalmDialogButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
