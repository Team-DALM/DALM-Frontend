import "../widgets/vision_detail/profile_record_calendar.dart";

import 'package:dalm/core/widgets/dalm_loading_skeleton.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/features/moment/data/providers/moment_data_providers.dart';
import 'package:dalm/features/moment/domain/entities/monthly_moment_summary.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_composition_card.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_scene_card.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_time_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileVisionDetailScreen extends ConsumerWidget {
  const ProfileVisionDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryState = ref.watch(currentMonthMomentSummaryProvider);
    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: summaryState.maybeWhen(
          data: (summary) => '${_monthNumber(summary.month)}월의 시선',
          orElse: () => '이번 달의 시선',
        ),
        showBackButton: true,
        infoLabel: 'AI 분석',
        dividerIndent: 20,
        titleStyle: DalmTypography.bodyBold.copyWith(
          color: DalmColors.textPrimary,
          fontSize: 14,
        ),
      ),
      body: summaryState.when(
        loading: () =>
            const DalmLoadingSkeleton(DalmLoadingLayout.profileInsight),
        error: (error, stackTrace) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(currentMonthMomentSummaryProvider),
            child: const Text('월별 시선 요약을 불러오지 못했어요. 다시 시도'),
          ),
        ),
        data: (summary) => _SummaryContent(summary),
      ),
    );
  }

  int _monthNumber(String month) {
    return int.tryParse(month.split('-').last) ?? DateTime.now().month;
  }
}

class _SummaryContent extends StatelessWidget {
  const _SummaryContent(this.summary);

  final MonthlyMomentSummary summary;

  @override
  Widget build(BuildContext context) {
    final parts = summary.month.split('-');
    final year = parts.isEmpty
        ? DateTime.now().year
        : int.tryParse(parts.first);
    final month = parts.length < 2
        ? DateTime.now().month
        : int.tryParse(parts[1]);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${_englishMonth(month ?? DateTime.now().month)} ${year ?? DateTime.now().year} · ${summary.photoCount} MOMENTS',
            style: DalmTypography.caption.copyWith(
              color: DalmColors.secondaryAction,
              fontSize: 9,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            summary.analyzedPhotoCount < 3
                ? '이번 달의 기록을 아직 분석하고 있어요.'
                : '이번 달 ${summary.analyzedPhotoCount}개의 순간에\n나만의 시선이 담겼어요.',
            style: DalmTypography.serifHeadline.copyWith(
              color: DalmColors.textPrimary,
              fontSize: 22,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 22),
          ProfileRecordCalendar(
            month: DateTime(
              year ?? DateTime.now().year,
              month ?? DateTime.now().month,
            ),
          ),
          const SizedBox(height: 20),
          ProfileSceneCard(features: summary.topFeatures),
          const SizedBox(height: 20),
          ProfileTimeCard(hour: summary.mostFrequentHour),
          const SizedBox(height: 20),
          ProfileCompositionCard(
            features: summary.topFeatures,
            analyzedPhotoCount: summary.analyzedPhotoCount,
          ),
        ],
      ),
    );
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
    return months[month.clamp(1, 12).toInt() - 1];
  }
}
