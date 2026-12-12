import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../domain/entities/moment_status.dart';
import '../../domain/entities/moment_summary.dart';
import '../moment_date.dart';
import '../view_models/moment_list_view_model.dart';
import '../view_models/moment_tab_count_provider.dart';
import '../widgets/moment_gallery_tile.dart';
import '../widgets/moment_month_sheet.dart';

const momentTabs = [
  MomentStatus.searching,
  MomentStatus.matched,
  MomentStatus.expired,
];
const _labels = ['탐색 중', '발견', '지나간 순간'];
const _empty = ['탐색 중인 순간이 없어요.', '아직 발견한 순간이 없어요.', '지나간 순간이 없어요.'];

class MomentPage extends ConsumerWidget {
  const MomentPage({
    super.key,
    this.initialTab,
    required this.onBrowse,
    required this.onSearchingMomentTap,
    required this.onMatchedMomentTap,
    required this.onExpiredMomentTap,
  });
  final MomentStatus? initialTab;
  final ValueChanged<MomentStatus> onBrowse;
  final ValueChanged<String> onSearchingMomentTap;
  final ValueChanged<String> onMatchedMomentTap;
  final ValueChanged<String> onExpiredMomentTap;

  void _open(MomentSummary item) {
    switch (item.status) {
      case MomentStatus.searching:
        onSearchingMomentTap(item.photoId);
      case MomentStatus.expired:
        onExpiredMomentTap(item.photoId);
      case MomentStatus.matched:
        if (item.matchId != null) onMatchedMomentTap(item.matchId!);
      case MomentStatus.hidden:
        return;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(momentMonthProvider);
    final counts = [
      for (final s in momentTabs) ref.watch(momentTabCountProvider(s)).value,
    ];
    String label(int i) =>
        counts[i] == null ? _labels[i] : '${_labels[i]} ${counts[i]}';
    final browse = initialTab != null;
    final bottom = MediaQuery.paddingOf(context).bottom + 20;
    return Scaffold(
      backgroundColor: DalmColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(browse ? 0 : 20, 12, 16, 8),
              child: Row(
                children: [
                  if (browse) const BackButton(),
                  Expanded(
                    child: Text(
                      '순간들',
                      style: DalmTypography.serifHeadline.copyWith(
                        color: DalmColors.textPrimary,
                        fontSize: 26,
                      ),
                    ),
                  ),
                  const MomentMonthFilter(),
                ],
              ),
            ),
            if (!browse)
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    await Future.wait([
                      for (final s in momentTabs)
                        ref
                            .read(momentListViewModelProvider(s).notifier)
                            .refresh(),
                    ]);
                  },
                  child: ListView(
                    key: ValueKey(month),
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.only(bottom: bottom),
                    children: [
                      for (int i = 0; i < momentTabs.length; i++) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 6, 12, 0),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  label(i),
                                  style: DalmTypography.title,
                                ),
                              ),
                              TextButton(
                                key: ValueKey('browse-${momentTabs[i].name}'),
                                onPressed: () => onBrowse(momentTabs[i]),
                                style: TextButton.styleFrom(
                                  foregroundColor: DalmColors.textWarm,
                                ),
                                child: const Text('모두 보기'),
                              ),
                            ],
                          ),
                        ),
                        _Gallery(
                          status: momentTabs[i],
                          preview: true,
                          onTap: _open,
                        ),
                      ],
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: DefaultTabController(
                  length: 3,
                  initialIndex: momentTabs.indexOf(initialTab!),
                  child: Column(
                    children: [
                      TabBar(
                        isScrollable: true,
                        tabAlignment: TabAlignment.start,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        labelPadding: EdgeInsets.zero,
                        dividerColor: Colors.transparent,
                        indicatorSize: TabBarIndicatorSize.tab,
                        indicator: const ShapeDecoration(
                          color: DalmColors.primaryAction,
                          shape: StadiumBorder(),
                        ),
                        indicatorPadding: const EdgeInsets.symmetric(
                          vertical: 4,
                        ),
                        labelColor: Colors.white,
                        unselectedLabelColor: DalmColors.textWarm,
                        labelStyle: DalmTypography.bodyBold,
                        tabs: [
                          for (int i = 0; i < 3; i++)
                            Tab(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 13,
                                ),
                                child: Text(label(i)),
                              ),
                            ),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            for (final status in momentTabs)
                              _Gallery(
                                key: ValueKey((month, status)),
                                status: status,
                                preview: false,
                                onTap: _open,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Gallery extends ConsumerWidget {
  const _Gallery({
    super.key,
    required this.status,
    required this.preview,
    required this.onTap,
  });
  final MomentStatus status;
  final bool preview;
  final ValueChanged<MomentSummary> onTap;

  Widget _tile(MomentSummary item, {bool small = false}) => MomentGalleryTile(
    key: ValueKey(item.photoId),
    item: item,
    onTap: () => onTap(item),
    thumbnail: small,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = momentListViewModelProvider(status);
    final result = ref.watch(provider);
    final items = result.isReloading ? null : result.value?.items;
    if (items == null || items.isEmpty) {
      final placeholder = SizedBox(
        height: 90,
        child: Center(
          child: result.hasError
              ? TextButton(
                  onPressed: () => ref.invalidate(provider),
                  child: const Text('다시 시도'),
                )
              : result.isLoading
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(
                  _empty[momentTabs.indexOf(status)],
                  style: DalmTypography.body.copyWith(
                    color: DalmColors.textSecondary,
                  ),
                ),
        ),
      );
      if (preview) return placeholder;
      return RefreshIndicator(
        onRefresh: ref.read(provider.notifier).refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [placeholder],
        ),
      );
    }
    if (preview) {
      if (status == MomentStatus.matched) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _tile(items.first),
        );
      }
      if (status == MomentStatus.expired) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _row(items.take(4).toList(), 4, small: true),
        );
      }
      final width = (MediaQuery.sizeOf(context).width * .405).clamp(
        136.0,
        198.0,
      );
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final item in items) ...[
              if (item != items.first) const SizedBox(width: 12),
              SizedBox(width: width, child: _tile(item)),
            ],
          ],
        ),
      );
    }
    final state = result.requireValue;
    final columns = status == MomentStatus.searching
        ? 2
        : status == MomentStatus.expired
        ? 3
        : 1;
    final groups = <String, List<MomentSummary>>{};
    for (final item in items) {
      final key = status == MomentStatus.expired
          ? momentMonthKey(item.registeredAt)
          : '';
      (groups[key] ??= []).add(item);
    }
    final rows = <Widget>[];
    for (final entry in groups.entries) {
      if (entry.key.isNotEmpty) {
        rows.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Text(
                  momentMonthLabel(entry.key),
                  style: DalmTypography.bodyBold,
                ),
                const SizedBox(width: 12),
                const Expanded(child: Divider()),
              ],
            ),
          ),
        );
      }
      final group = entry.value;
      for (var i = 0; i < group.length; i += columns) {
        rows.add(
          Padding(
            padding: EdgeInsets.only(bottom: columns == 3 ? 8 : 16),
            child: _row(
              group.sublist(i, (i + columns).clamp(0, group.length)),
              columns,
            ),
          ),
        );
      }
    }
    if (state.hasNext) {
      rows.add(
        TextButton(
          onPressed: state.isLoadingMore
              ? null
              : () async {
                  try {
                    await ref.read(provider.notifier).loadMore();
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('다음 순간들을 불러오지 못했어요.')),
                      );
                    }
                  }
                },
          child: Text(state.isLoadingMore ? '불러오는 중…' : '더 보기'),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: ref.read(provider.notifier).refresh,
      child: ListView(
        key: PageStorageKey((status, ref.watch(momentMonthProvider))),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          MediaQuery.paddingOf(context).bottom + 20,
        ),
        children: rows,
      ),
    );
  }

  Widget _row(List<MomentSummary> items, int columns, {bool small = false}) =>
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < columns; i++) ...[
            if (i > 0) SizedBox(width: columns == 2 ? 12 : 8),
            Expanded(
              child: i < items.length
                  ? _tile(items[i], small: small)
                  : const SizedBox.shrink(),
            ),
          ],
        ],
      );
}
