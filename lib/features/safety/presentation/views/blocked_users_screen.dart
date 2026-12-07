import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/features/safety/presentation/view_models/blocked_users_view_model.dart';
import 'package:dalm/features/safety/presentation/widgets/blocked_user_card.dart';
import 'package:dalm/features/safety/presentation/widgets/blocked_users_info_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BlockedUsersScreen extends ConsumerStatefulWidget {
  const BlockedUsersScreen({super.key});

  @override
  ConsumerState<BlockedUsersScreen> createState() =>
      _BlockedUsersScreenState();
}

class _BlockedUsersScreenState extends ConsumerState<BlockedUsersScreen> {
  final Set<String> _unblockingIds = {};

  Future<void> _refresh() async {
    try {
      await ref.read(blockedUsersProvider.notifier).refresh();
    } on Object catch (error) {
      if (!mounted) return;
      _showError(error);
    }
  }

  Future<void> _unblock(BlockedUser user) async {
    if (!_unblockingIds.add(user.id)) return;
    setState(() {});

    try {
      await ref.read(blockedUsersProvider.notifier).unblock(user.id);
    } on Object catch (error) {
      if (!mounted) return;
      _showError(error);
    } finally {
      if (mounted) {
        setState(() => _unblockingIds.remove(user.id));
      } else {
        _unblockingIds.remove(user.id);
      }
    }
  }

  void _showError(Object error) {
    final message = BlockedUsersViewModel.messageFor(error);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(blockedUsersProvider);
    final users = state.value ?? const <BlockedUser>[];

    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: '차단된 익명 사용자',
        showBackButton: true,
        leadingWidth: 44,
        dividerIndent: 20,
        infoLabel: '${users.length}명',
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          color: DalmColors.secondaryAction,
          backgroundColor: DalmColors.surface,
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: [
              Text(
                '다시 만나지 않기로 한 시선',
                style: DalmTypography.serifHeadline.copyWith(
                  color: DalmColors.textInk,
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 11),
              Text(
                '차단된 사용자와는 사진이 매칭되지 않고 엽서를 주고받을 수 없어요.',
                style: DalmTypography.caption.copyWith(
                  fontSize: 9,
                  color: DalmColors.textSecondary,
                ),
              ),
              const SizedBox(height: 42),
              ...state.when(
                loading: () => List<Widget>.generate(
                  2,
                  (index) => const Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: _BlockedUserSkeleton(),
                  ),
                ),
                error: (error, stackTrace) => [
                  _BlockedUsersError(
                    message: BlockedUsersViewModel.messageFor(error),
                    onRetry: _refresh,
                  ),
                ],
                data: (users) {
                  if (users.isEmpty) return [const _EmptyBlockedUsers()];
                  return users.map((user) {
                    final item = BlockedUserItem(
                      id: user.id,
                      name: user.nickname,
                      blockedAt: _formatDate(user.blockedAt),
                    );
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: BlockedUserCard(
                        user: item,
                        onUnblock: _unblockingIds.contains(user.id)
                            ? null
                            : () => _unblock(user),
                      ),
                    );
                  }).toList();
                },
              ),
              if (users.isNotEmpty) ...[
                const SizedBox(height: 52),
                const BlockedUsersInfoCard(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

String _formatDate(DateTime value) {
  final local = value.toLocal();
  return '${local.month}월 ${local.day}일';
}

class _EmptyBlockedUsers extends StatelessWidget {
  const _EmptyBlockedUsers();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 700,
      child: Align(
        alignment: const Alignment(0, -0.25),
        child: Text(
          '차단한 사용자가 없어요.',
          style: DalmTypography.body.copyWith(
            color: DalmColors.textSecondary,
            fontSize: 16
          ),
        ),
      ),
    );
  }
}

class _BlockedUsersError extends StatelessWidget {
  const _BlockedUsersError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: DalmTypography.caption.copyWith(
              color: DalmColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          TextButton(onPressed: onRetry, child: const Text('다시 시도')),
        ],
      ),
    );
  }
}

class _BlockedUserSkeleton extends StatelessWidget {
  const _BlockedUserSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 104,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      decoration: BoxDecoration(
        color: DalmColors.surface,
        borderRadius: BorderRadius.circular(9),
      ),
      child: const Row(
        children: [
          _SkeletonBlock(width: 56, height: 56, radius: 28),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _SkeletonBlock(width: 96, height: 12),
                SizedBox(height: 10),
                _SkeletonBlock(width: 132, height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({
    required this.width,
    required this.height,
    this.radius = 4,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: DalmColors.border,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
