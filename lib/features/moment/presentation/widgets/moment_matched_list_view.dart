import 'package:dalm/core/widgets/dalm_refresh.dart';
import 'package:dalm/core/widgets/dalm_loading_skeleton.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../domain/entities/moment_status.dart';
import '../view_models/moment_list_view_model.dart';
import 'moment_matched_card.dart';

class MomentMatchedListView extends ConsumerStatefulWidget {
  const MomentMatchedListView({super.key, required this.onMomentTap});

  final ValueChanged<String> onMomentTap;

  @override
  ConsumerState<MomentMatchedListView> createState() {
    return _MomentMatchedListViewState();
  }
}

class _MomentMatchedListViewState extends ConsumerState<MomentMatchedListView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_handleScroll)
      ..dispose();

    super.dispose();
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) {
      return;
    }

    // 목록 끝에서 약 240px 전부터 다음 페이지를 요청한다.
    if (_scrollController.position.extentAfter > 240) {
      return;
    }

    unawaited(_loadMore());
  }

  Future<void> _loadMore() async {
    final provider = momentListViewModelProvider(MomentStatus.matched);

    try {
      await ref.read(provider.notifier).loadMore();
    } catch (_) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('다음 순간들을 불러오지 못했어요.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = momentListViewModelProvider(MomentStatus.matched);

    final momentState = ref.watch(provider);

    return momentState.when(
      loading: () {
        return const DalmLoadingSkeleton(DalmLoadingLayout.momentList);
      },
      error: (error, stackTrace) {
        return _MatchedMomentErrorView(
          message: error.toString(),
          onRetry: () {
            ref.read(provider.notifier).refresh();
          },
        );
      },
      data: (state) {
        if (state.items.isEmpty) {
          return _MatchedMomentEmptyView(
            onRefresh: () {
              return ref.read(provider.notifier).refresh();
            },
          );
        }

        final footerCount = state.isLoadingMore ? 1 : 0;

        return DalmRefresh(
          onRefresh: () {
            return ref.read(provider.notifier).refresh();
          },
          child: ListView.separated(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
            itemCount: state.items.length + footerCount + 1,
            separatorBuilder: (context, index) {
              return const SizedBox(height: 20);
            },
            itemBuilder: (context, index) {
              if (index == state.items.length + footerCount) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    '두 장면을 누르면 매칭 상세와 엽서를 확인할 수 있어요.',
                    textAlign: TextAlign.center,
                    style: DalmTypography.caption.copyWith(
                      color: DalmColors.textSecondary,
                    ),
                  ),
                );
              }
              if (index >= state.items.length) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                );
              }

              final moment = state.items[index];

              return MomentMatchedCard(
                moment: moment,
                onTap: () {
                  widget.onMomentTap(moment.matchId!);
                },
              );
            },
          ),
        );
      },
    );
  }
}

class _MatchedMomentEmptyView extends StatelessWidget {
  const _MatchedMomentEmptyView({required this.onRefresh});

  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return DalmRefresh(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        children: [
          const SizedBox(height: 120),
          const Icon(
            Icons.photo_outlined,
            size: 36,
            color: DalmColors.textDisabled,
          ),
          const SizedBox(height: 16),
          Text(
            '발견한 순간이 없어요.',
            textAlign: TextAlign.center,
            style: DalmTypography.bodyBold.copyWith(
              color: DalmColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '닮은 순간을 찾으면\n여기에 모아 보여드릴게요.',
            textAlign: TextAlign.center,
            style: DalmTypography.body.copyWith(
              color: DalmColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _MatchedMomentErrorView extends StatelessWidget {
  const _MatchedMomentErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '발견한 순간을 불러오지 못했어요.',
              textAlign: TextAlign.center,
              style: DalmTypography.bodyBold.copyWith(
                color: DalmColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: DalmTypography.caption.copyWith(
                color: DalmColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('다시 시도')),
          ],
        ),
      ),
    );
  }
}
