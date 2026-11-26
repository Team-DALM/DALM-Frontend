import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/features/safety/presentation/widgets/blocked_user_card.dart';
import 'package:dalm/features/safety/presentation/widgets/blocked_users_info_card.dart';
import 'package:flutter/material.dart';

class BlockedUsersScreen extends StatefulWidget {
  const BlockedUsersScreen({
    super.key,
    this.users = _previewUsers,
    this.onUnblock,
  });

  final List<BlockedUserItem> users;
  final ValueChanged<BlockedUserItem>? onUnblock;

  static const _previewUsers = [
    BlockedUserItem(
      id: 'blocked-41',
      name: '평범한 여행자 41',
      blockedAt: '8월 9일',
      source: '신고한 사진',
    ),
    BlockedUserItem(
      id: 'blocked-18',
      name: '평범한 여행자 18',
      blockedAt: '7월 27일',
      source: '받은 엽서',
    ),
  ];

  @override
  State<BlockedUsersScreen> createState() => _BlockedUsersScreenState();
}

class _BlockedUsersScreenState extends State<BlockedUsersScreen> {
  late final List<BlockedUserItem> _users;

  @override
  void initState() {
    super.initState();
    _users = [...widget.users];
  }

  void _unblock(BlockedUserItem user) {
    setState(() => _users.removeWhere((candidate) => candidate.id == user.id));
    widget.onUnblock?.call(user);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: '차단된 익명 사용자',
        showBackButton: true,
        leadingWidth: 44,
        dividerIndent: 20,
        infoLabel: '${_users.length}명',
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '다시 만나지 않기로 한 시선',
                style: DalmTypography.serifHeadline.copyWith(
                  color: DalmColors.textInk,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '차단된 사용자와는 사진이 매칭되지 않고 엽서를 주고받을 수 없어요.',
                style: DalmTypography.caption.copyWith(
                  fontSize: 9,
                  color: DalmColors.textSecondary,
                ),
              ),
              const SizedBox(height: 32),
              if (_users.isEmpty)
                const _EmptyBlockedUsers()
              else
                ..._users.map(
                  (user) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: BlockedUserCard(
                      user: user,
                      onUnblock: () => _unblock(user),
                    ),
                  ),
                ),
              const SizedBox(height: 30),
              const BlockedUsersInfoCard(),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyBlockedUsers extends StatelessWidget {
  const _EmptyBlockedUsers();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160,
      child: Center(
        child: Text(
          '차단한 사용자가 없어요.',
          style: DalmTypography.body.copyWith(
            color: DalmColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
