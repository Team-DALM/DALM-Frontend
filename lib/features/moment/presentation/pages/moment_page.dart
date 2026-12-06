import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_app_bar.dart';
import '../../domain/entities/moment_status.dart';
import '../view_models/moment_tab_count_provider.dart';
import '../widgets/moment_searching_list_view.dart';
import '../widgets/moment_matched_list_view.dart';
import '../widgets/moment_expired_list_view.dart';

class MomentPage extends StatelessWidget {
  const MomentPage({
    super.key,
    required this.onRecordPressed,
    required this.onSearchingMomentTap,
    required this.onMatchedMomentTap,
    required this.onExpiredMomentTap,
  });

  final VoidCallback onRecordPressed;
  final ValueChanged<String> onSearchingMomentTap;
  final ValueChanged<String> onMatchedMomentTap;
  final ValueChanged<String> onExpiredMomentTap;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: DalmColors.background,
        appBar: DalmAppBar(
          title: 'PARALLEL',
          actionLabel: '나의 기록',
          onActionPressed: onRecordPressed,
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 24, 24, 20),
              child: Text('나의 순간들', style: DalmTypography.serifHeadline),
            ),
            const _MomentTabBar(),
            Expanded(
              child: TabBarView(
                children: [
                  MomentSearchingListView(onMomentTap: onSearchingMomentTap),
                  MomentMatchedListView(onMomentTap: onMatchedMomentTap),
                  MomentExpiredListView(onMomentTap: onExpiredMomentTap),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MomentTabBar extends ConsumerWidget {
  const _MomentTabBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchingCount = ref
        .watch(momentTabCountProvider(MomentStatus.searching))
        .asData
        ?.value;
    final matchedCount = ref
        .watch(momentTabCountProvider(MomentStatus.matched))
        .asData
        ?.value;
    final expiredCount = ref
        .watch(momentTabCountProvider(MomentStatus.expired))
        .asData
        ?.value;
    return TabBar(
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      labelPadding: const EdgeInsets.only(right: 24),
      indicatorSize: TabBarIndicatorSize.label,
      dividerColor: Colors.transparent,
      indicator: const UnderlineTabIndicator(
        borderSide: BorderSide(color: DalmColors.secondaryAction, width: 3),
      ),
      labelColor: DalmColors.textPrimary,
      unselectedLabelColor: DalmColors.textSecondary,
      labelStyle: DalmTypography.bodyBold,
      unselectedLabelStyle: DalmTypography.body,
      tabs: [
        Tab(
          height: 48,
          text: _labelWithCount(label: '탐색 중', count: searchingCount),
        ),
        Tab(
          height: 48,
          text: _labelWithCount(label: '발견', count: matchedCount),
        ),
        Tab(
          height: 48,
          text: _labelWithCount(label: '지나간 순간', count: expiredCount),
        ),
      ],
    );
  }

  String _labelWithCount({required String label, required int? count}) {
    if (count == null) {
      return label;
    }

    return '$label $count';
  }
}
