import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/authenticated_network_image_provider.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/features/match/data/providers/match_data_providers.dart';
import 'package:dalm/features/moment/domain/entities/moment_summary.dart';
import 'package:dalm/features/moment/domain/entities/moment_status.dart';
import 'package:dalm/features/moment/presentation/view_models/moment_list_view_model.dart';
import 'package:dalm/features/moment/presentation/view_models/moment_tab_count_provider.dart';
import 'package:dalm/features/postcard/domain/postcard_repository.dart';
import 'package:dalm/features/postcard/presentation/postcard_providers.dart';
import 'package:dalm/features/safety/presentation/view_models/hidden_items_view_model.dart';
import 'package:dalm/features/safety/presentation/widgets/hidden_items_info_card.dart';
import 'package:dalm/features/safety/presentation/widgets/hidden_letter_card.dart';
import 'package:dalm/features/safety/presentation/widgets/hidden_postcard_card.dart';
import 'package:dalm/features/safety/presentation/widgets/safety_category_tabs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HiddenItemsScreen extends ConsumerStatefulWidget {
  const HiddenItemsScreen({super.key});

  @override
  ConsumerState<HiddenItemsScreen> createState() =>
      _HiddenItemsScreenState();
}

class _HiddenItemsScreenState extends ConsumerState<HiddenItemsScreen> {
  int _selectedTab = 0;
  final Set<String> _restoringIds = {};

  Future<void> _refresh() async {
    try {
      await ref.read(hiddenItemsProvider.notifier).refresh();
    } on Object catch (error) {
      if (!mounted) return;
      _showError(error);
    }
  }

  Future<void> _restoreMoment(MomentSummary moment) async {
    final matchId = moment.matchId;
    if (matchId == null || _restoringIds.contains(matchId)) return;
    setState(() => _restoringIds.add(matchId));

    try {
      await ref.read(updateMatchVisibilityProvider)(matchId, false);
      if (!mounted) return;
      ref.invalidate(momentListViewModelProvider(MomentStatus.matched));
      ref.invalidate(momentTabCountProvider(MomentStatus.matched));
      ref.read(hiddenItemsProvider.notifier).removeMoment(matchId);
    } on Object catch (error) {
      if (!mounted) return;
      _showError(error);
    } finally {
      if (mounted) setState(() => _restoringIds.remove(matchId));
    }
  }

  Future<void> _restorePostcard(HiddenPostcardEntry entry) async {
    final postcardId = entry.postcard.id;
    if (_restoringIds.contains(postcardId)) return;
    setState(() => _restoringIds.add(postcardId));

    try {
      await ref.read(updatePostcardVisibilityProvider)(postcardId, false);
      if (!mounted) return;
      ref.invalidate(postcardFolderProvider(entry.folder));
      ref.read(hiddenItemsProvider.notifier).removePostcard(postcardId);
    } on Object catch (error) {
      if (!mounted) return;
      _showError(error);
    } finally {
      if (mounted) setState(() => _restoringIds.remove(postcardId));
    }
  }

  void _showError(Object error) {
    final message = error.toString().replaceFirst('NetworkException: ', '');
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(hiddenItemsProvider);
    final data = state.value;

    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: '숨긴 항목',
        showBackButton: true,
        leadingWidth: 44,
        dividerIndent: 20,
        infoLabel: '관리',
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
              SafetyCategoryTabs(
                selectedIndex: _selectedTab,
                onSelected: (index) => setState(() => _selectedTab = index),
                momentCount: data?.moments.length ?? 0,
                postcardCount: data?.postcards.length ?? 0,
              ),
              const SizedBox(height: 4),
              Text(
                _selectedTab == 0
                    ? '숨긴 순간은 다른 목록에 나타나지 않으며 언제든 되돌릴 수 있어요.'
                    : '숨긴 엽서는 엽서함에서 보이지 않지만 삭제되지 않아요.',
                style: DalmTypography.caption.copyWith(
                  fontSize: 9,
                  color: DalmColors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              ...state.when(
                loading: () => List<Widget>.generate(
                  2,
                  (index) => const Padding(
                    padding: EdgeInsets.only(bottom: 14),
                    child: _HiddenItemSkeleton(),
                  ),
                ),
                error: (error, stackTrace) => [
                  _HiddenItemsError(
                    message: error
                        .toString()
                        .replaceFirst('NetworkException: ', ''),
                    onRetry: _refresh,
                  ),
                ],
                data: _buildCards,
              ),
              if ((_selectedTab == 0 && (data?.moments.isNotEmpty ?? false)) ||
                  (_selectedTab == 1 &&
                      (data?.postcards.isNotEmpty ?? false))) ...[
                const SizedBox(height: 28),
                if (_selectedTab == 0)
                  const HiddenItemsInfoCard()
                else
                  const _PostcardRestoreNotice(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildCards(HiddenItemsData data) {
    if (_selectedTab == 0) {
      if (data.moments.isEmpty) {
        return const [_HiddenItemsEmpty(message: '숨긴 순간이 없어요.')];
      }
      return data.moments.map((moment) {
        final item = HiddenPostcardItem(
          id: moment.matchId!,
          image: AuthenticatedNetworkImageProvider(moment.imageUrl),
          hiddenAt: _formatDateTime(moment.matchedAt ?? moment.registeredAt),
          title: moment.aiTitle ?? '제목 없는 순간',
          description: '숨긴 매칭의 사진이에요.',
        );
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: HiddenPostcardCard(
            item: item,
            onRestore: _restoringIds.contains(item.id)
                ? null
                : () => _restoreMoment(moment),
          ),
        );
      }).toList();
    }

    if (data.postcards.isEmpty) {
      return const [_HiddenItemsEmpty(message: '숨긴 엽서가 없어요.')];
    }
    return data.postcards.map((entry) {
      final postcard = entry.postcard;
      final item = HiddenLetterItem(
        id: postcard.id,
        image: AuthenticatedNetworkImageProvider(postcard.thumbnailUrl),
        hiddenAt: _formatDate(postcard.sentAt),
        direction: entry.folder == PostcardFolder.received
            ? '받은 엽서'
            : '보낸 엽서',
        message: postcard.content,
      );
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: HiddenLetterCard(
          item: item,
          onRestore: _restoringIds.contains(item.id)
              ? null
              : () => _restorePostcard(entry),
        ),
      );
    }).toList();
  }
}

String _formatDate(DateTime value) {
  final local = value.toLocal();
  return '${local.month}월 ${local.day}일';
}

String _formatDateTime(DateTime value) {
  final local = value.toLocal();
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '${_formatDate(local)} · $hour:$minute';
}

class _HiddenItemsEmpty extends StatelessWidget {
  const _HiddenItemsEmpty({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 700,
      child: Align(
        alignment: const Alignment(0, -0.25),
        child: Text(
          message,
          style: DalmTypography.body.copyWith(
            fontSize: 16,
            color: DalmColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _HiddenItemsError extends StatelessWidget {
  const _HiddenItemsError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 142,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: DalmTypography.caption.copyWith(
              fontSize: 10,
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

class _HiddenItemSkeleton extends StatefulWidget {
  const _HiddenItemSkeleton();

  @override
  State<_HiddenItemSkeleton> createState() => _HiddenItemSkeletonState();
}

class _HiddenItemSkeletonState extends State<_HiddenItemSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _opacity = Tween<double>(begin: 0.4, end: 0.8).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: Container(
        height: 142,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: DalmColors.surface,
          borderRadius: BorderRadius.circular(9),
        ),
        child: const Row(
          children: [
            _SkeletonBlock(width: 96, height: 120, radius: 6),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _SkeletonBlock(width: 72, height: 8),
                  SizedBox(height: 12),
                  _SkeletonBlock(width: 150, height: 12),
                  SizedBox(height: 10),
                  _SkeletonBlock(width: 132, height: 8),
                  SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerRight,
                    child: _SkeletonBlock(width: 80, height: 30, radius: 15),
                  ),
                ],
              ),
            ),
          ],
        ),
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

class _PostcardRestoreNotice extends StatelessWidget {
  const _PostcardRestoreNotice();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        '완전히 삭제하려면 엽서를 다시 표시한 뒤 삭제 메뉴를 이용해주세요.',
        textAlign: TextAlign.center,
        style: DalmTypography.caption.copyWith(
          fontSize: 9,
          color: DalmColors.textSecondary,
        ),
      ),
    );
  }
}
