import 'package:dalm/core/widgets/dalm_dialog.dart';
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
    return DalmDialogFrame(
      title: '카메라 사용 권한이 필요해요',
      message: '오늘의 사진을 촬영하기 위해 사용하며 허락 없이 카메라를 실행하지 않아요.',
      actions: [
        DalmDialogButton(
          label: '카메라 사용 허용',
          onPressed: () => _closeThen(context, onAllow),
        ),
        DalmDialogButton(
          label: '지금은 허용하지 않기',
          variant: DalmDialogButtonVariant.secondary,
          onPressed: () => _closeThen(context, onDeny),
        ),
      ],
      children: const [
        DalmDialogNotes(['설정에서 언제든 변경할 수 있어요.']),
      ],
    );
  }
}
