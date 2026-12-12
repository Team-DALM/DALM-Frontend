import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/features/moment/data/providers/moment_data_providers.dart';
import 'package:dalm/features/moment/domain/entities/monthly_moment_summary.dart';
import 'package:dalm/features/profile/domain/entities/profile_overview.dart';
import 'package:dalm/features/profile/presentation/routes/profile_routes.dart';
import 'package:dalm/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:dalm/features/profile/presentation/widgets/main/profile_recent_records.dart';
import 'package:dalm/features/profile/presentation/widgets/main/profile_settings_tile.dart';
import 'package:dalm/features/profile/presentation/widgets/main/profile_stats.dart';
import 'package:dalm/features/profile/presentation/widgets/main/profile_traveler_card.dart';
import 'package:dalm/features/profile/presentation/widgets/main/profile_vision_card.dart';
import 'package:dalm/features/profile/presentation/widgets/main/profile_vision_pending_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileViewModelProvider);
    final monthlyMomentsState = ref.watch(currentMonthMomentsProvider);
    final monthlySummaryState = ref.watch(currentMonthMomentSummaryProvider);

    return Scaffold(
      backgroundColor: DalmColors.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(currentMonthMomentsProvider);
            ref.invalidate(currentMonthMomentSummaryProvider);
            await ref.read(profileViewModelProvider.notifier).refresh();
          },
          child: SingleChildScrollView(
            key: const Key('profile-scroll-view'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              20,
              16,
              20,
              MediaQuery.paddingOf(context).bottom + 20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '나의 시선',
                  style: DalmTypography.serifHeadline.copyWith(
                    color: DalmColors.textPrimary,
                    fontSize: 26,
                  ),
                ),
                const SizedBox(height: 13),
                profileState.when(
                  data: (profile) => ProfileTravelerCard(
                    nickname: profile.nickname,
                    recordSince: _formatRecordSince(profile.createdAt),
                    onTap: () =>
                        context.push(ProfileRouteLocations.accountSettings),
                  ),
                  loading: () => ProfileTravelerCard(
                    nickname: '',
                    recordSince: '',
                    isLoading: true,
                  ),
                  error: (error, stackTrace) => ProfileTravelerCard(
                    nickname: '프로필을 불러오지 못했어요.',
                    recordSince: '화면을 새로고침하여 다시 시도해 주세요.',
                  ),
                ),
                const SizedBox(height: 19),
                monthlySummaryState.when(
                  data: (summary) => summary.analyzedPhotoCount < 3
                      ? ProfileVisionPendingCard(
                          monthLabel: _monthLabel(summary.month),
                        )
                      : ProfileVisionCard(
                          vision: _visionFromSummary(summary),
                          onTap: () =>
                              context.push(ProfileRouteLocations.insight),
                        ),
                  loading: () => ProfileVisionPendingCard(
                    monthLabel: _englishMonth(DateTime.now().month),
                  ),
                  error: (error, stackTrace) => ProfileVisionPendingCard(
                    monthLabel: _englishMonth(DateTime.now().month),
                  ),
                ),
                const SizedBox(height: 24),
                profileState.when(
                  data: (profile) => ProfileStats(
                    photoCount: profile.photoCount,
                    matchCount: profile.matchCount,
                    receivedPostcardCount: profile.receivedPostcardCount,
                  ),
                  loading: () => const ProfileStats(isLoading: true),
                  error: (error, stackTrace) => const ProfileStats(),
                ),
                const SizedBox(height: 22),
                ProfileRecentRecords(
                  moments: monthlyMomentsState,
                  totalCount: monthlySummaryState.when(
                    data: (summary) => summary.photoCount,
                    loading: () => null,
                    error: (error, stackTrace) => null,
                  ),
                  onRetry: () => ref.invalidate(currentMonthMomentsProvider),
                  onViewAll: () => context.go(AppRoutes.moments),
                ),
                const SizedBox(height: 28),
                ProfileSettingsTile(
                  key: const Key('notification-settings-tile'),
                  label: '알림 설정',
                  icon: const Icon(
                    Icons.notifications_none_rounded,
                    color: DalmColors.textPrimary,
                    size: 26,
                  ),
                  onTap: () =>
                      context.push(ProfileRouteLocations.notificationSettings),
                ),
                const SizedBox(height: 8),
                ProfileSettingsTile(
                  key: const Key('privacy-settings-tile'),
                  label: '개인정보 설정',
                  icon: Image.asset(
                    'assets/icons/profile_privacy_settings.png',
                    width: 24,
                    height: 24,
                  ),
                  onTap: () =>
                      context.push(ProfileRouteLocations.privacySettings),
                ),
                const SizedBox(height: 8),
                ProfileSettingsTile(
                  key: const Key('account-settings-tile'),
                  label: '계정 설정',
                  icon: const Icon(
                    Icons.account_circle_outlined,
                    color: DalmColors.textPrimary,
                    size: 24,
                  ),
                  onTap: () =>
                      context.push(ProfileRouteLocations.accountSettings),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatRecordSince(DateTime createdAt) {
    final localDate = createdAt.toLocal();
    return '${localDate.year}년 ${localDate.month}월부터 기록 중';
  }

  String _englishMonth(int month) {
    const months = [
      'JANUARY',
      'FEBRUARY',
      'MARCH',
      'APRIL',
      'MAY',
      'JUNE',
      'JULY',
      'AUGUST',
      'SEPTEMBER',
      'OCTOBER',
      'NOVEMBER',
      'DECEMBER',
    ];

    return months[month - 1];
  }

  String _monthLabel(String month) {
    final value = int.tryParse(month.split('-').last);
    return value == null || value < 1 || value > 12
        ? month.toUpperCase()
        : _englishMonth(value);
  }

  ProfileVision _visionFromSummary(MonthlyMomentSummary summary) {
    final features = summary.topFeatures;
    return ProfileVision(
      month: _monthLabel(summary.month),
      summary: '이번 달 ${summary.analyzedPhotoCount}개의 순간에\n나만의 시선이 담겼어요.',
      keywords: features
          .take(4)
          .map((feature) => feature.label)
          .toList(growable: false),
      metrics: features
          .take(2)
          .map(
            (feature) => ProfileVisionMetric(
              label: feature.label,
              value: (feature.count / summary.analyzedPhotoCount * 100)
                  .round()
                  .clamp(0, 100)
                  .toInt(),
            ),
          )
          .toList(growable: false),
    );
  }
}
