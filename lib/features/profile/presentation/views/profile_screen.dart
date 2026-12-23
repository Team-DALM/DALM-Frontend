import 'package:dalm/core/widgets/dalm_refresh.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/core/widgets/dalm_sheet.dart';
import 'package:dalm/core/widgets/dalm_tab_header.dart';
import 'package:dalm/features/moment/data/providers/moment_data_providers.dart';
import 'package:dalm/features/profile/presentation/routes/profile_routes.dart';
import 'package:dalm/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:dalm/features/profile/presentation/widgets/main/profile_language_sheet.dart';
import 'package:dalm/features/profile/presentation/widgets/main/profile_month_carousel.dart';
import 'package:dalm/features/profile/presentation/widgets/main/profile_settings_tile.dart';
import 'package:dalm/features/profile/presentation/widgets/main/profile_stats.dart';
import 'package:dalm/features/profile/presentation/widgets/shared/profile_identity_row.dart';
import 'package:dalm/l10n/app_language.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  /// 달 카드로 보여 주는 최대 개월 수.
  static const _maxMonths = 12;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileViewModelProvider);
    // 계정이 바뀐 뒤 불러오는 동안 앞 계정의 이름이 남아 보이지 않게 한다.
    final profile = profileState.asData?.value;
    final currentMonth =
        ref.watch(currentMonthMomentSummaryProvider).value?.month ??
        _monthKey(_nowInKorea());
    // 이번 달 카드가 옆으로 밀려나 있을 때 다시 받다 실패해도 사진을 잃지 않게 한다.
    ref.listen(currentMonthMomentsProvider, (_, _) {});
    final l10n = context.l10n;

    // 앱 바가 없는 화면이라 상태 바 글자색을 직접 정한다.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: DalmColors.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DalmTabHeader(title: l10n.profileTabTitle),
              Expanded(
                child: DalmRefresh(
                  onRefresh: () async {
                    final succeeded = await ref
                        .read(profileViewModelProvider.notifier)
                        .refresh();
                    if (!context.mounted) return;
                    if (succeeded) {
                      // 화면 밖의 달은 버리는 순간 내용도 사라지므로,
                      // 새로 받을 수 있을 때만 버린다.
                      ref
                        ..invalidate(currentMonthMomentsProvider)
                        ..invalidate(currentMonthMomentSummaryProvider)
                        ..invalidate(monthMomentsProvider)
                        ..invalidate(monthMomentSummaryProvider);
                      return;
                    }
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(context.l10n.commonRefreshFailed),
                        ),
                      );
                  },
                  child: SingleChildScrollView(
                    key: const Key('profile-scroll-view'),
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.only(
                      top: 8,
                      bottom: MediaQuery.paddingOf(context).bottom + 20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ProfileMonthCarousel(
                          months: _months(currentMonth, profile?.createdAt),
                          showPreviousIfAlone: profile?.createdAt != null,
                          onOpen: (month) => context.push(
                            month == null
                                ? ProfileRouteLocations.insight
                                : ProfileRouteLocations.insightOf(month),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            children: [
                              // 이름은 기록 수와 한 묶음으로 읽히도록 바로 위에 둔다.
                              // 누르면 계정(로그인 정보, 로그아웃, 탈퇴)으로 간다.
                              ProfileIdentityRow(
                                nickname: profile?.nickname,
                                joinedAt: profile?.createdAt,
                                isLoading:
                                    profileState.isLoading && profile == null,
                                onTap: () => context.push(
                                  ProfileRouteLocations.accountSettings,
                                ),
                              ),
                              const SizedBox(height: 8),
                              profileState.when(
                                data: (profile) => ProfileStats(
                                  photoCount: profile.photoCount,
                                  matchCount: profile.matchCount,
                                  receivedPostcardCount:
                                      profile.receivedPostcardCount,
                                ),
                                loading: () =>
                                    const ProfileStats(isLoading: true),
                                error: (error, stackTrace) =>
                                    const ProfileStats(),
                              ),
                              // 계정과 상관없는 설정은 화면 하나에 모으지 않고 바로 꺼내 둔다.
                              ProfileSettingsTile(
                                key: const Key('notification-settings-tile'),
                                label: l10n.profileNotificationTitle,
                                onTap: () => context.push(
                                  ProfileRouteLocations.notificationSettings,
                                ),
                              ),
                              ProfileSettingsTile(
                                key: const Key('privacy-settings-tile'),
                                label: l10n.profilePrivacyTitle,
                                onTap: () => context.push(
                                  ProfileRouteLocations.privacySettings,
                                ),
                              ),
                              ProfileSettingsTile(
                                key: const Key('language-settings-tile'),
                                label: l10n.profileLanguageTitle,
                                value: profileLanguageValue(
                                  ref.watch(appLanguageProvider),
                                  l10n,
                                ),
                                onTap: () => showDalmSheet<void>(
                                  context,
                                  useRootNavigator: true,
                                  builder: (_) => const ProfileLanguageSheet(),
                                ),
                              ),
                              ProfileSettingsTile(
                                key: const Key('app-info-tile'),
                                label: l10n.profileAppInfoTitle,
                                onTap: () =>
                                    context.push(ProfileRouteLocations.appInfo),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 이번 달부터 가입한 달까지 거슬러 올라가는 'YYYY-MM' 목록.
  List<String> _months(String currentMonth, DateTime? joinedAt) {
    final parts = currentMonth.split('-');
    final year = int.tryParse(parts.first);
    final month = parts.length < 2 ? null : int.tryParse(parts[1]);
    if (year == null || month == null) return [currentMonth];

    final joined = joinedAt == null ? null : _inKorea(joinedAt);
    final months = <String>[];
    for (var back = 0; back < _maxMonths; back++) {
      final date = DateTime(year, month - back);
      if (back > 0 &&
          (joined == null ||
              date.isBefore(DateTime(joined.year, joined.month)))) {
        break;
      }
      months.add(_monthKey(date));
    }
    return months;
  }

  static DateTime _nowInKorea() => _inKorea(DateTime.now());

  static DateTime _inKorea(DateTime date) =>
      date.toUtc().add(const Duration(hours: 9));

  static String _monthKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}';
}
