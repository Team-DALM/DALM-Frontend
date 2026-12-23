import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_word_text.dart';
import 'package:dalm/features/profile/presentation/widgets/shared/profile_skeleton_bar.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

/// 프로필 줄. 동그란 사람 모양 옆에 이름과 기록을 시작한 때를 적는다.
///
/// 나 탭에서는 [onTap]을 줘서 계정 화면으로 가는 줄로 쓰고,
/// 계정 화면에서는 [onTap] 없이 누구의 계정인지 보여 주는 데 쓴다.
class ProfileIdentityRow extends StatelessWidget {
  const ProfileIdentityRow({
    super.key,
    required this.nickname,
    required this.joinedAt,
    required this.isLoading,
    this.onTap,
  });

  final String? nickname;
  final DateTime? joinedAt;
  final bool isLoading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: _row(context.l10n),
    );
    if (onTap == null) return row;
    return Semantics(
      button: true,
      hint: context.l10n.profileAccountTitle,
      child: InkWell(
        key: const Key('profile-account-link'),
        onTap: onTap,
        child: row,
      ),
    );
  }

  Widget _row(AppLocalizations l10n) {
    final joined = joinedAt?.toLocal();
    return Row(
      children: [
        // 프로필 사진을 받지 않으므로 사람 모양으로 자리를 채운다.
        ExcludeSemantics(
          child: Container(
            key: const Key('profile-avatar'),
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: DalmColors.surfaceMuted,
              shape: BoxShape.circle,
              border: Border.all(color: DalmColors.border),
            ),
            child: const Icon(
              CupertinoIcons.person,
              size: 24,
              color: DalmColors.navigationInactive,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 3),
                  child: ProfileSkeletonBar(width: 96, height: 18),
                )
              else
                Text(
                  nickname == null || nickname!.isEmpty
                      ? l10n.profileIdentityFallbackName
                      : nickname!,
                  key: const Key('profile-nickname'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DalmTypography.title.copyWith(
                    color: DalmColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
              const SizedBox(height: 2),
              DalmWordText(
                joined == null
                    ? (isLoading ? ' ' : l10n.profileIdentityLoadFailed)
                    : l10n.profileIdentityRecordingSince(
                        joined.year,
                        '${joined.month}',
                      ),
                style: DalmTypography.caption.copyWith(
                  color: DalmColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (onTap != null)
          const Icon(
            CupertinoIcons.chevron_right,
            color: DalmColors.textWarm,
            size: 15,
          ),
      ],
    );
  }
}
