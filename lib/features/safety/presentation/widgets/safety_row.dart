import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_line.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_word_text.dart';
import 'package:flutter/material.dart';

/// 안전 화면의 한 줄 틀. 나 탭의 줄처럼 카드로 감싸지 않고 아래 줄로만 나눈다.
class SafetyRow extends StatelessWidget {
  const SafetyRow({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = DecoratedBox(
      decoration: const BoxDecoration(border: DalmLine.bottom),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: child,
      ),
    );
    if (onTap == null) return row;
    return InkWell(onTap: onTap, child: row);
  }
}

/// 목록 아래에 붙이는 안내 글. 카드 없이 글만 둔다.
class SafetyNote extends StatelessWidget {
  const SafetyNote({
    super.key,
    required this.title,
    required this.description,
    required this.helper,
  });

  final String title;
  final String description;
  final String helper;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: DalmTypography.bodyBold.copyWith(
              color: DalmColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          DalmWordText(
            description,
            style: DalmTypography.caption.copyWith(
              color: DalmColors.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 4),
          DalmWordText(
            helper,
            style: DalmTypography.caption.copyWith(
              color: DalmColors.secondaryAction,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

/// 구역 이름. 나 탭 안쪽 화면의 구역 이름과 같은 모양이다.
class SafetySectionLabel extends StatelessWidget {
  const SafetySectionLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 2),
      child: Text(
        label,
        style: DalmTypography.caption.copyWith(color: DalmColors.textSecondary),
      ),
    );
  }
}
