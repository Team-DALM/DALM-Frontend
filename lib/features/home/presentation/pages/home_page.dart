import 'package:dalm/core/widgets/dalm_loading_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/dalm_colors.dart';
import '../../../../core/widgets/dalm_app_bar.dart';
import '../../../notification/presentation/providers/unread_notification_count_provider.dart';
import '../../../match/presentation/routes/match_routes.dart';
import '../../../match/data/providers/match_data_providers.dart';
import '../../../moment/presentation/routes/moment_routes.dart';
import '../view_models/home_view_model.dart';
import '../widgets/home_content.dart';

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
      appBar: DalmAppBar(
        title: 'DALM',
        infoLabel: _formatDate(DateTime.now()),
        hasUnreadNotification: hasUnreadNotification,
        onNotificationPressed: () {
          context.push(AppRoutes.notifications);
        },
      ),
      body: homeState.when(
        loading: () => const DalmLoadingSkeleton(DalmLoadingLayout.home),
        error: (error, stackTrace) => _HomeErrorView(
          onRetry: () {
            ref.read(homeViewModelProvider.notifier).refresh();
          },
        ),
        data: (home) => HomeContent(
          home: home,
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
    );
  }

  String _formatDate(DateTime dateTime) {
    const monthNames = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];

    final localDate = dateTime.toLocal();
    final month = monthNames[localDate.month - 1];
    final day = localDate.day.toString().padLeft(2, '0');

    return '$month $day';
  }
}

class _HomeErrorView extends StatelessWidget {
  const _HomeErrorView({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('홈 데이터를 불러오지 못했어요.', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('다시 시도')),
          ],
        ),
      ),
    );
  }
}
