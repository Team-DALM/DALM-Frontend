import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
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
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 36),
      backgroundColor: DalmColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: SizedBox(
          height: 414,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 18),
            child: Column(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: DalmColors.background,
                    shape: BoxShape.circle,
                  ),
                  child: Image.asset('assets/icons/block_user.png'),
                ),
                const SizedBox(height: 17),
                Text(
                  '상대방을 차단할까요?',
                  style: DalmTypography.title.copyWith(
                    color: DalmColors.textInk,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 19),
                Text(
                  '차단하면 서로의 사진이 다시 매칭되지 않으며\n'
                  '주고받은 엽서는 내 화면에서 숨겨져요.',
                  textAlign: TextAlign.center,
                  style: DalmTypography.caption.copyWith(
                    fontSize: 10,
                    height: 1.8,
                    color: DalmColors.textWarm,
                  ),
                ),
                const SizedBox(height: 28),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: DalmColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '상대방은 차단 여부를 알 수 없어요.',
                        style: DalmTypography.caption.copyWith(
                          fontSize: 9,
                          color: DalmColors.secondaryAction,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '설정 › 개인정보 및 안전 › 차단 목록에서 해제할 수 있어요.',
                        style: DalmTypography.caption.copyWith(
                          fontSize: 8,
                          height: 1.6,
                          color: DalmColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    onPressed: () => _block(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: DalmColors.destructive,
                      foregroundColor: DalmColors.textInverse,
                      elevation: 0,
                      textStyle: DalmTypography.button.copyWith(fontSize: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: const Text('차단하기'),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(
                    foregroundColor: DalmColors.textWarm,
                    minimumSize: const Size(double.infinity, 36),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    '취소',
                    style: DalmTypography.caption.copyWith(fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
