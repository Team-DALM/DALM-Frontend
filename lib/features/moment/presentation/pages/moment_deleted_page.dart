import 'package:dalm/core/widgets/dalm_fixed_actions.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_app_bar.dart';
import '../../../../core/widgets/dalm_bottom_navigation_bar.dart';
import '../../../../core/widgets/dalm_button.dart';
import '../../domain/entities/moment_management.dart';

class MomentDeletedPage extends StatelessWidget {
  const MomentDeletedPage({
    super.key,
    required this.result,
    required this.onReturnToMoments,
    required this.onNavigationTap,
  });
  final MomentDeletionResult result;
  final VoidCallback onReturnToMoments;
  final ValueChanged<int> onNavigationTap;

  @override
  Widget build(BuildContext context) {
    final nextRecord = switch (result.canRegisterToday) {
      true => '오늘 등록 가능',
      false => '오늘 등록 불가',
      null => '오늘 화면에서 확인',
    };
    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: result.wasTodayPhoto ? '오늘의 기록' : '순간 관리',
        showBackButton: true,
        onBackPressed: onReturnToMoments,
      ),
      bottomNavigationBar: DalmBottomNavigationBar(
        currentIndex: 1,
        onTap: onNavigationTap,
      ),
      body: SafeArea(
        top: false,
        child: DalmFixedActions(
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(
                  child: _CircleIcon(
                    icon: Icons.visibility_off_outlined,
                    color: DalmColors.secondaryAction,
                    size: 72,
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  '이 장면을 놓아주었어요.',
                  textAlign: TextAlign.center,
                  style: DalmTypography.serifHeadline,
                ),
                const SizedBox(height: 12),
                Text(
                  '사진을 삭제하고 탐색을 중단했어요.',
                  textAlign: TextAlign.center,
                  style: DalmTypography.caption.copyWith(
                    fontSize: 10,
                    color: DalmColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 40),
                CustomPaint(
                  foregroundPainter: const _DashedBorder(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: DalmColors.surface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const _CircleIcon(
                          icon: Icons.delete_outline_rounded,
                          color: DalmColors.destructive,
                          size: 48,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          '탐색이 중단됐어요.',
                          textAlign: TextAlign.center,
                          style: DalmTypography.bodyBold,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '이 사진으로 더 이상 닮은 장면을 찾지 않아요.',
                          textAlign: TextAlign.center,
                          style: DalmTypography.caption.copyWith(
                            fontSize: 10,
                            color: DalmColors.textSecondary,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Divider(height: 1, color: DalmColors.border),
                        ),
                        _SummaryRow(
                          label: result.wasTodayPhoto ? '오늘의 사진' : '선택한 사진',
                          value: '삭제됨',
                          color: DalmColors.destructive,
                        ),
                        const SizedBox(height: 12),
                        _SummaryRow(
                          label: '다음 기록',
                          value: nextRecord,
                          color: DalmColors.textPrimary,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            DalmButton(label: '순간들로 돌아가기', onPressed: onReturnToMoments),
          ],
        ),
      ),
    );
  }
}

class _CircleIcon extends StatelessWidget {
  const _CircleIcon({
    required this.icon,
    required this.color,
    required this.size,
  });
  final IconData icon;
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(
      color: DalmColors.surfaceMuted,
      shape: BoxShape.circle,
    ),
    child: Icon(icon, color: color, size: size / 2),
  );
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    required this.color,
  });
  final String label;
  final String value;
  final Color color;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: DalmTypography.caption.copyWith(
            fontSize: 10,
            color: DalmColors.textSecondary,
          ),
        ),
      ),
      const SizedBox(width: 16),
      Expanded(
        child: Text(
          value,
          textAlign: TextAlign.right,
          style: DalmTypography.caption.copyWith(fontSize: 10, color: color),
        ),
      ),
    ],
  );
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder();
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(10)),
      );
    final paint = Paint()
      ..color = DalmColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final metric in path.computeMetrics()) {
      for (double offset = 0; offset < metric.length; offset += 10) {
        canvas.drawPath(
          metric.extractPath(offset, (offset + 5).clamp(0, metric.length)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorder oldDelegate) => false;
}
