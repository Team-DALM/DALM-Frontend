import 'package:dalm/core/widgets/dalm_loading_skeleton.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/dalm_colors.dart';
import '../../../notification/presentation/providers/unread_notification_count_provider.dart';
import '../../../match/presentation/routes/match_routes.dart';
import '../../../match/data/providers/match_data_providers.dart';
import '../../../moment/presentation/routes/moment_routes.dart';
import '../view_models/home_view_model.dart';
import '../widgets/home_content.dart';

import 'package:dalm/core/widgets/dalm_entrance.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewedMatches = ref.watch(viewedMatchesProvider);
    final homeState = ref.watch(homeViewModelProvider);
    final unreadCount = ref.watch(unreadNotificationCountProvider).value;
    final hasUnreadNotification = (unreadCount ?? 0) > 0;

    return Scaffold(
      backgroundColor: DalmColors.background,
      body: DalmEntrance(
        // 로딩이 끝나 내용이 뜰 때 한 번 더 떠오르게 한다.
        key: ValueKey(homeState.hasValue),
        child: homeState.when(
          loading: () => const SafeArea(
            child: DalmLoadingSkeleton(DalmLoadingLayout.home),
          ),
          error: (error, stackTrace) => _HomeErrorView(
            onRetry: () {
              ref.read(homeViewModelProvider.notifier).refresh();
            },
          ),
          data: (home) => HomeContent(
            home: home,
            hasUnread: hasUnreadNotification,
            onNotifications: () => context.push(AppRoutes.notifications),
            onAllMoments: () => context.go(AppRoutes.moments),
            todayMatchViewed:
                home.todayPhoto?.match?.viewedAt != null ||
                viewedMatches.contains(home.todayPhoto?.match?.matchId),
            onRefresh: () {
              return ref.read(homeViewModelProvider.notifier).refresh();
            },
            onPhotoUpload: () {
              // 오늘의 사진 등록 화면으로 이동
              context.push(AppRoutes.photoUpload);
            },
            onMatchTap: (matchId) {
              final todayMatch = home.todayPhoto?.match;
              final viewed =
                  viewedMatches.contains(matchId) ||
                  (todayMatch?.matchId == matchId &&
                      todayMatch?.viewedAt != null);
              context.push(
                viewed
                    ? MatchRouteLocations.detail(matchId)
                    : MatchRouteLocations.reveal(matchId),
              );
            },
            onSearchingMomentTap: (photoId) {
              context.push(MomentRouteLocations.detail(photoId));
            },
          ),
        ),
      ),
    );
  }
}

class _HomeErrorView extends StatelessWidget {
  const _HomeErrorView({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.homeLoadFailed, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: Text(l10n.commonRetry)),
          ],
        ),
      ),
    );
  }
}
