import 'package:flutter/material.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_app_bar.dart';

class MomentPage extends StatelessWidget {
  const MomentPage({super.key, required this.onRecordPressed});

  final VoidCallback onRecordPressed;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: SafeArea(
        bottom: false,
        child: ColoredBox(
          color: DalmColors.background,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DalmAppBar(
                title: 'PARALLEL',
                actionLabel: '나의 기록',
                onActionPressed: onRecordPressed,
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 24, 24, 20),
                child: Text('나의 순간들', style: DalmTypography.serifHeadline),
              ),
              const _MomentTabBar(),
              const Expanded(
                child: TabBarView(
                  children: [
                    _MomentTabPlaceholder(label: '탐색 중'),
                    _MomentTabPlaceholder(label: '발견'),
                    _MomentTabPlaceholder(label: '지나간 순간'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MomentTabBar extends StatelessWidget {
  const _MomentTabBar();

  @override
  Widget build(BuildContext context) {
    return TabBar(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      labelPadding: EdgeInsets.zero,
      indicatorSize: TabBarIndicatorSize.tab,
      dividerColor: DalmColors.border,
      indicatorColor: DalmColors.textPrimary,
      indicatorWeight: 2,
      labelColor: DalmColors.textPrimary,
      unselectedLabelColor: DalmColors.textSecondary,
      labelStyle: DalmTypography.bodyBold,
      unselectedLabelStyle: DalmTypography.body,
      tabs: const [
        Tab(text: '탐색 중'),
        Tab(text: '발견'),
        Tab(text: '지나간 순간'),
      ],
    );
  }
}

class _MomentTabPlaceholder extends StatelessWidget {
  const _MomentTabPlaceholder({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        '$label 목록',
        style: DalmTypography.body.copyWith(color: DalmColors.textSecondary),
      ),
    );
  }
}
