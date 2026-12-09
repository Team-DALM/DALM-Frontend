import 'package:flutter/material.dart';

import '../../domain/entities/home_overview.dart';
import 'home_empty_searching_section.dart';
import 'home_recent_match_section.dart';
import 'home_searching_moment_section.dart';
import 'home_today_section.dart';

class HomeContent extends StatelessWidget {
  const HomeContent({
    super.key,
    required this.home,
    this.todayMatchViewed = false,
    required this.onRefresh,
    required this.onPhotoUpload,
    required this.onMatchTap,
    required this.onSearchingMomentTap,
  });

  final HomeOverview home;
  final Future<void> Function() onRefresh;
  final bool todayMatchViewed;
  final VoidCallback onPhotoUpload;
  final ValueChanged<String> onMatchTap;
  final ValueChanged<String> onSearchingMomentTap;

  @override
  Widget build(BuildContext context) {
    final hasRecentMatch = home.recentMatch != null;
    final shouldShowEmptySearching =
        home.failedSections.isEmpty &&
        home.todayPhoto == null &&
        home.searchingMoments.isEmpty &&
        !hasRecentMatch;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          if (home.failedSections.contains(HomeSection.recentMatch)) ...[
            _SectionRetry(label: '최근 매칭', onRetry: onRefresh),
            const SizedBox(height: 20),
          ] else if (home.recentMatch case final recentMatch?) ...[
            HomeRecentMatchSection(
              match: recentMatch,
              unviewedMatchCount: home.unviewedMatchCount,
              onTap: () => onMatchTap(recentMatch.matchId),
            ),
            const SizedBox(height: 28),
          ],

          if (home.failedSections.contains(HomeSection.today))
            _SectionRetry(label: '오늘의 사진', onRetry: onRefresh)
          else
            HomeTodaySection(
              canRegister: home.canRegister,
              photo: home.todayPhoto,
              matchViewed: todayMatchViewed,
              layout: hasRecentMatch
                  ? HomeTodaySectionLayout.compact
                  : HomeTodaySectionLayout.primary,
              onPhotoUpload: onPhotoUpload,
              onMatchTap: onMatchTap,
            ),

          if (shouldShowEmptySearching) ...[
            const SizedBox(height: 28),
            const HomeEmptySearchingSection(),
          ],

          if (home.failedSections.contains(HomeSection.searching)) ...[
            const SizedBox(height: 20),
            _SectionRetry(label: '탐색 중인 순간', onRetry: onRefresh),
          ] else if (home.searchingMoments.isNotEmpty) ...[
            const SizedBox(height: 28),
            HomeSearchingMomentSection(
              moments: home.searchingMoments,
              onMomentTap: onSearchingMomentTap,
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionRetry extends StatelessWidget {
  const _SectionRetry({required this.label, required this.onRetry});

  final String label;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(label),
    subtitle: const Text('불러오지 못했어요.'),
    trailing: TextButton(onPressed: onRetry, child: const Text('다시 시도')),
    contentPadding: EdgeInsets.zero,
  );
}
