import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:flutter/material.dart';

/// 시선 상세의 한 구역. 카드로 감싸지 않고 위 줄과 제목으로만 나눈다.
/// [trailing]은 제목 오른쪽에 붙는 한 줄 요약이다.
class ProfileAnalysisCard extends StatelessWidget {
  const ProfileAnalysisCard({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
  });

  final String title;
  final String? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 1, color: DalmColors.border),
        const SizedBox(height: 24),
        // 한 줄에 다 들어가면 오른쪽 끝에, 좁거나 글씨가 크면 다음 줄로 내린다.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: 12,
          runSpacing: 4,
          children: [
            Text(
              title,
              style: DalmTypography.title.copyWith(
                fontSize: 17,
                height: 1.3,
                color: DalmColors.textPrimary,
              ),
            ),
            if (trailing != null)
              Text(
                trailing!,
                style: DalmTypography.body.copyWith(
                  fontSize: 13,
                  height: 1.4,
                  color: DalmColors.textSecondary,
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        child,
      ],
    );
  }
}
