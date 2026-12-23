import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_word_text.dart';
import 'package:flutter/material.dart';

/// 시선 상세에서 한 가지를 읽어 주는 구역: 작은 이름, 큰 한 줄, 그 아래 그래프.
class ProfileVisionSection extends StatelessWidget {
  const ProfileVisionSection({
    super.key,
    required this.label,
    this.statement,
    this.note,
    this.child,
  });

  final String label;

  /// 이 구역에서 가장 먼저 읽을 한 줄.
  final String? statement;
  final String? note;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final noteStyle = DalmTypography.body.copyWith(
      height: 20 / 14,
      color: DalmColors.textWarm,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 1),
        const SizedBox(height: 28),
        Semantics(
          header: true,
          child: Text(
            label,
            style: noteStyle.copyWith(fontWeight: FontWeight.w500),
          ),
        ),
        if (statement case final statement?) ...[
          const SizedBox(height: 6),
          DalmWordText(
            statement,
            style: DalmTypography.display.copyWith(
              color: DalmColors.textPrimary,
            ),
          ),
        ],
        if (note case final note?) ...[
          const SizedBox(height: 4),
          DalmWordText(note, style: noteStyle),
        ],
        ?child,
      ],
    );
  }
}
