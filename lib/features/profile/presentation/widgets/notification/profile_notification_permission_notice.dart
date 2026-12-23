import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_line.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_word_text.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// 휴대폰이 DALM 알림을 막고 있을 때 스위치 위에 두는 안내.
///
/// 스위치는 서버에 저장하는 설정이라 켜져 있어도 휴대폰이 막으면 오지 않는다.
/// 아래 줄들과 같이 카드 없이 글과 줄로만 나눈다.
class ProfileNotificationPermissionNotice extends StatelessWidget {
  const ProfileNotificationPermissionNotice({
    super.key,
    required this.actionLabel,
    required this.onAction,
  });

  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(border: DalmLine.bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 14),
          DalmWordText(
            context.l10n.profileNotificationBlockedMessage,
            style: DalmTypography.body.copyWith(
              color: DalmColors.textPrimary,
              height: 1.5,
            ),
          ),
          TextButton(
            key: const Key('notification-permission-action'),
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: DalmColors.secondaryAction,
              alignment: Alignment.centerLeft,
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 48),
            ),
            child: Text(
              actionLabel,
              style: DalmTypography.bodyBold.copyWith(
                color: DalmColors.secondaryAction,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
