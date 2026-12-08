import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:flutter/material.dart';

Future<void> showMatchManagementBottomSheet(
  BuildContext context, {
  required VoidCallback onSaveToPostcards,
  required VoidCallback onHide,
  required VoidCallback onReport,
  VoidCallback? onReportUser,
  required VoidCallback onBlock,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: DalmColors.overlay,
    builder: (context) => MatchManagementBottomSheet(
      onSaveToPostcards: onSaveToPostcards,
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
    required this.onSaveToPostcards,
    required this.onHide,
    required this.onReport,
    this.onReportUser,
    required this.onBlock,
  });

  final VoidCallback onSaveToPostcards;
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
    return Material(
      color: DalmColors.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          10,
          20,
          12 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(child: _BottomSheetHandle()),
            const SizedBox(height: 20),
            Text(
              '이 평범한 순간 관리',
              style: DalmTypography.bodyBold.copyWith(
                color: DalmColors.textInk,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 19),
            _ManagementActionTile(
              key: const Key('saveMatchToPostcards'),
              title: '내 기록만 보관하기',
              description: '상대 사진을 숨기고 내 사진만 남겨요.',
              titleColor: DalmColors.secondaryAction,
              onTap: () => _closeThen(context, onSaveToPostcards),
            ),
            const SizedBox(height: 8),
            _ManagementActionTile(
              key: const Key('hideMatch'),
              title: '이 순간 숨기기',
              description: '목록에서 숨기며 언제든 다시 표시할 수 있어요.',
              onTap: () => _closeThen(context, onHide),
            ),
            const SizedBox(height: 8),
            _ManagementActionTile(
              key: const Key('reportMatchPhoto'),
              title: '사진 신고하기',
              description: '문제되는 사진과 신고 사유를 확인해요.',
              titleColor: DalmColors.destructive,
              onTap: () => _closeThen(context, onReport),
            ),
            const SizedBox(height: 8),
            if (onReportUser case final reportUser?) ...[
              _ManagementActionTile(
                title: '사용자 신고',
                description: '신고가 접수되면 상대도 함께 차단돼요.',
                titleColor: DalmColors.destructive,
                onTap: () => _closeThen(context, reportUser),
              ),
              const SizedBox(height: 8),
            ],
            _ManagementActionTile(
              key: const Key('blockMatchUser'),
              title: '익명 사용자 차단',
              description: '서로의 사진이 다시 매칭되지 않아요.',
              titleColor: DalmColors.destructive,
              onTap: () => _closeThen(context, onBlock),
            ),
            const SizedBox(height: 37),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                style: TextButton.styleFrom(
                  foregroundColor: DalmColors.textSecondary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(
                  '취소',
                  style: DalmTypography.body.copyWith(
                    color: DalmColors.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomSheetHandle extends StatelessWidget {
  const _BottomSheetHandle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 5,
      decoration: BoxDecoration(
        color: DalmColors.warmBorder,
        borderRadius: BorderRadius.circular(99),
      ),
    );
  }
}

class _ManagementActionTile extends StatelessWidget {
  const _ManagementActionTile({
    super.key,
    required this.title,
    required this.description,
    required this.onTap,
    this.titleColor = DalmColors.textInk,
  });

  final String title;
  final String description;
  final Color titleColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DalmColors.surfaceMuted,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 13, 12, 13),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: DalmTypography.bodyBold.copyWith(
                        fontSize: 11,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Text(
                      description,
                      style: DalmTypography.caption.copyWith(
                        fontSize: 8,
                        color: DalmColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: DalmColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
