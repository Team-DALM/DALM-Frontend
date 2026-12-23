import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/core/widgets/dalm_entrance.dart';
import 'package:dalm/core/widgets/dalm_loading_skeleton.dart';
import 'package:dalm/features/moment/data/providers/moment_data_providers.dart';
import 'package:dalm/features/moment/domain/entities/monthly_moment_summary.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_record_calendar.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_scene_card.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_time_card.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_vision_hero.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_vision_stats.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_weekday_card.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 월별 시선 상세(리디자인 시안 B): 나 탭 달 카드의 사진을 맨 위까지 펼치고,
/// 그 아래에 한 달 기록을 숫자·달력·도넛·시계·요일 막대로 이어 보여 준다.
class ProfileVisionDetailScreen extends ConsumerStatefulWidget {
  const ProfileVisionDetailScreen({super.key, this.month});

  /// 볼 달('YYYY-MM'). 없으면 이번 달이다.
  final String? month;

  @override
  ConsumerState<ProfileVisionDetailScreen> createState() =>
      _ProfileVisionDetailScreenState();
}

class _ProfileVisionDetailScreenState
    extends ConsumerState<ProfileVisionDetailScreen> {
  final _heroKey = GlobalKey();

  /// 사진이 앱 바 밑으로 다 지나가면 앱 바를 보통 모양으로 되돌린다.
  bool _pastHero = false;

  /// 사진 위에서 내리기 시작하면 앱 바 바탕을 먹색으로 채워(0~1),
  /// 사진 속 제목이 앱 바 글씨와 겹치지 않게 한다.
  double _shade = 0;

  /// 이 화면에서 불러온 요약. 다시 불러오다 실패해도 보던 내용을 지우지 않는다.
  MonthlyMomentSummary? _shown;

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) {
      return false;
    }
    final heroHeight = _heroKey.currentContext?.size?.height ?? 300;
    final bar = MediaQuery.paddingOf(context).top + kToolbarHeight;
    final pixels = notification.metrics.pixels;
    final past = pixels > heroHeight - bar;
    // 사진 속 글씨는 앱 바 아래 52만큼 떨어져 있어 그 전에 다 채운다.
    final shade = ((pixels / 44).clamp(0.0, 1.0) * 20).round() / 20;
    if (past != _pastHero || shade != _shade) {
      setState(() {
        _pastHero = past;
        _shade = shade;
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final month = widget.month;
    final provider = month == null
        ? currentMonthMomentSummaryProvider
        : monthMomentSummaryProvider(month);
    final latest = ref.watch(provider);
    if (latest case AsyncData(:final value)) _shown = value;
    final summaryState = switch (_shown) {
      final shown? => AsyncData(shown),
      null => latest,
    };
    // 내용이 뜨면 사진 위에 흰 앱 바를 얹고, 불러오는 동안은 보통 앱 바를 쓴다.
    final overPhoto = summaryState.hasValue && !_pastHero;
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: DalmColors.background,
      extendBodyBehindAppBar: summaryState.hasValue,
      appBar: DalmAppBar(
        title: summaryState.maybeWhen(
          data: (summary) =>
              l10n.profileVisionTitleMonth('${_monthNumber(summary.month)}'),
          orElse: () => month == null
              ? l10n.profileVisionTitleThisMonth
              : l10n.profileVisionTitlePast,
        ),
        showBackButton: true,
        onDark: overPhoto,
        backgroundColor: overPhoto
            ? DalmColors.primaryAction.withValues(alpha: _shade)
            : null,
      ),
      body: DalmEntrance(
        // 로딩이 끝나 내용이 뜰 때 한 번 더 떠오르게 한다.
        key: ValueKey(summaryState.hasValue),
        child: summaryState.when(
          loading: () =>
              const DalmLoadingSkeleton(DalmLoadingLayout.profileInsight),
          error: (error, stackTrace) => Center(
            child: TextButton(
              onPressed: () => ref.invalidate(provider),
              child: Text(l10n.profileVisionLoadFailedRetry),
            ),
          ),
          data: (summary) => NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: _SummaryContent(summary, monthKey: month, heroKey: _heroKey),
          ),
        ),
      ),
    );
  }

  int _monthNumber(String month) {
    return int.tryParse(month.split('-').last) ?? DateTime.now().month;
  }
}

class _SummaryContent extends ConsumerWidget {
  const _SummaryContent(
    this.summary, {
    required this.monthKey,
    required this.heroKey,
  });

  final MonthlyMomentSummary summary;
  final Key heroKey;

  /// 지난 달을 볼 때만 값이 있다.
  final String? monthKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parts = summary.month.split('-');
    final now = DateTime.now();
    final year = (parts.isEmpty ? null : int.tryParse(parts.first)) ?? now.year;
    final month =
        (parts.length < 2 ? null : int.tryParse(parts[1])) ?? now.month;
    final l10n = context.l10n;
    final analyzed = summary.analyzedPhotoCount;
    final records = ref
        .watch(
          monthKey == null
              ? currentMonthMomentsProvider
              : monthMomentsProvider(monthKey!),
        )
        .value
        ?.items;
    final date = DateTime(year, month);
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: 40 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfileVisionHero(
            key: heroKey,
            // 나 탭 달 카드와 같은 사진(그 달 첫 기록).
            coverUrl: records?.firstOrNull?.imageUrl,
            meta: l10n.profileVisionHeroMeta(
              year,
              '$month',
              summary.photoCount,
            ),
            headline: analyzed < 3
                ? (monthKey == null
                      ? l10n.profileVisionHeadlineAnalyzing
                      : l10n.profileVisionHeadlineTooFewPast('$month'))
                : (monthKey == null
                      ? l10n.profileVisionHeadlineThisMonth(analyzed)
                      : l10n.profileVisionHeadlinePastMonth(
                          '$month',
                          analyzed,
                        )),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ProfileVisionStats(month: date, records: records),
                ProfileRecordCalendar(monthKey: monthKey, month: date),
                const SizedBox(height: 32),
                ProfileSceneCard(
                  features: summary.topFeatures,
                  analyzedPhotoCount: summary.analyzedPhotoCount,
                ),
                const SizedBox(height: 32),
                ProfileTimeCard(hours: summary.registrationHours),
                if (records != null && records.isNotEmpty) ...[
                  const SizedBox(height: 32),
                  ProfileWeekdayCard(month: date, records: records),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
