import 'package:dalm/core/formatters/dalm_date.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:dalm/core/widgets/dalm_refresh.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/core/widgets/dalm_word_text.dart';
import 'package:dalm/features/safety/presentation/view_models/blocked_users_view_model.dart';
import 'package:dalm/features/safety/presentation/widgets/blocked_user_card.dart';
import 'package:dalm/features/safety/presentation/widgets/blocked_users_info_card.dart';
import 'package:dalm/features/safety/presentation/widgets/safety_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BlockedUsersScreen extends ConsumerStatefulWidget {
  const BlockedUsersScreen({super.key});

  @override
  ConsumerState<BlockedUsersScreen> createState() => _BlockedUsersScreenState();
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
      ..showSnackBar(SnackBar(content: DalmWordText(message)));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(blockedUsersProvider);
    final users = state.value ?? const <BlockedUser>[];

    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: context.l10n.safetyBlockedUsersTitle,
        showBackButton: true,
      ),
      body: SafeArea(
        top: false,
        child: DalmRefresh(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
            children: [
              DalmWordText(
                context.l10n.safetyBlockedUsersDescription,
                style: DalmTypography.caption.copyWith(
                  color: DalmColors.textSecondary,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 8),
              const Divider(height: 1),
              ...state.when(
                loading: () => List<Widget>.generate(
                  2,
                  (index) => const _BlockedUserSkeleton(),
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
                      blockedAt: dalmMonthDay(user.blockedAt),
                    );
                    return BlockedUserCard(
                      user: item,
                      onUnblock: _unblockingIds.contains(user.id)
                          ? null
                          : () => _unblock(user),
                    );
                  }).toList();
                },
              ),
              if (users.isNotEmpty) const BlockedUsersInfoCard(),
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
      height: 700,
      child: Align(
        alignment: const Alignment(0, -0.25),
        child: Text(
          context.l10n.safetyBlockedUsersEmpty,
          style: DalmTypography.body.copyWith(
            color: DalmColors.textSecondary,
            fontSize: 15,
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
          DalmWordText(
            message,
            textAlign: TextAlign.center,
            style: DalmTypography.caption.copyWith(
              color: DalmColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          TextButton(onPressed: onRetry, child: Text(context.l10n.commonRetry)),
        ],
      ),
    );
  }
}

class _BlockedUserSkeleton extends StatelessWidget {
  const _BlockedUserSkeleton();

  @override
  Widget build(BuildContext context) {
    return const SafetyRow(
      child: Row(
        children: [
          _SkeletonBlock(width: 48, height: 48, radius: 24),
          SizedBox(width: 12),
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
