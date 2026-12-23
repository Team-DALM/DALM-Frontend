import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_line.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

/// 설정으로 들어가는 한 줄. 카드로 감싸지 않고 아래 줄로만 나눈다.
class ProfileSettingsTile extends StatelessWidget {
  const ProfileSettingsTile({
    super.key,
    required this.label,
    required this.onTap,
    this.value,
  });

  final String label;

  /// 화살표 앞에 옅게 적는 값. 예: '48장'
  final String? value;
  final VoidCallback onTap;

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
                child: Text(
                  label,
                  style: DalmTypography.body.copyWith(
                    color: DalmColors.textPrimary,
                    fontSize: 15,
                  ),
                ),
              ),
              if (value != null) ...[
                Text(
                  value!,
                  style: DalmTypography.body.copyWith(
                    color: DalmColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 6),
              ],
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
