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
    return DalmDialogFrame(
      title: '상대방을 차단할까요?',
      message:
          '차단하면 서로의 사진이 다시 매칭되지 않으며 '
          '주고받은 엽서는 내 화면에서 숨겨져요.',
      actions: [
        DalmDialogButton(
          label: '차단하기',
          variant: DalmDialogButtonVariant.destructive,
          onPressed: () => _block(context),
        ),
        DalmDialogButton(
          label: '취소',
          variant: DalmDialogButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      children: const [
        DalmDialogNotes([
          '상대방은 차단 여부를 알 수 없어요.',
          '나 › 개인정보 및 안전 › 차단된 익명 사용자에서 해제할 수 있어요.',
        ]),
      ],
    );
  }
}
