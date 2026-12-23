import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_line.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_word_text.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

/// 설정 화면의 한 줄. 나 탭의 줄과 같이 카드로 감싸지 않고 아래 줄로만 나눈다.
///
/// [onTap]이 없으면 정보만 보여 주는 줄이라 화살표를 그리지 않는다.
class ProfileMenuTile extends StatelessWidget {
  const ProfileMenuTile({
    super.key,
    required this.label,
    this.caption,
    this.labelColor = DalmColors.textPrimary,
    this.onTap,
    this.showChevron,
  });

  final String label;
  final String? caption;
  final Color labelColor;
  final VoidCallback? onTap;

  /// 화살표를 그릴지. 정하지 않으면 [onTap]이 있을 때만 그린다.
  final bool? showChevron;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: DecoratedBox(
        decoration: const BoxDecoration(border: DalmLine.bottom),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: DalmTypography.body.copyWith(
                        color: labelColor,
                        fontSize: 15,
                      ),
                    ),
                    if (caption != null) ...[
                      const SizedBox(height: 4),
                      DalmWordText(
                        caption!,
                        style: DalmTypography.caption.copyWith(
                          color: DalmColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (showChevron ?? onTap != null)
                const Icon(
                  CupertinoIcons.chevron_right,
                  color: DalmColors.textWarm,
                  size: 15,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 설정 화면에서 줄 묶음 위에 적는 작은 이름.
class ProfileSectionLabel extends StatelessWidget {
  const ProfileSectionLabel(this.label, {super.key});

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
