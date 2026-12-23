import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/authenticated_network_image_provider.dart';
import 'package:dalm/core/widgets/dalm_photo_fade.dart';
import 'package:dalm/core/widgets/dalm_spinner.dart';
import 'package:dalm/features/moment/data/providers/moment_data_providers.dart';
import 'package:dalm/features/moment/domain/entities/moment_summary.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_analysis_card.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 한 달 달력. 기록한 날은 그날 사진으로 채우고 날짜를 흰 글씨로 얹는다.
class ProfileRecordCalendar extends ConsumerWidget {
  const ProfileRecordCalendar({super.key, required this.month, this.monthKey});
  final DateTime month;

  /// 지난 달('YYYY-MM')을 볼 때만 넘긴다. 없으면 이번 달 기록을 쓴다.
  final String? monthKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = monthKey == null
        ? currentMonthMomentsProvider
        : monthMomentsProvider(monthKey!);
    final records = ref.watch(provider);
    final l10n = context.l10n;
    return records.when(
      loading: () => ProfileAnalysisCard(
        title: l10n.profileCalendarTitle,
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: DalmSpinner(),
        ),
      ),
      error: (_, _) => ProfileAnalysisCard(
        title: l10n.profileCalendarTitle,
        child: Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => ref.invalidate(provider),
            child: Text(l10n.profileCalendarReload),
          ),
        ),
      ),
      data: (page) => _MonthGrid(month: month, records: page.items),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({required this.month, required this.records});

  final DateTime month;
  final List<MomentSummary> records;

  @override
  Widget build(BuildContext context) {
    final photos = <int, String>{};
    for (final record in records) {
      final date = record.registeredAt.toLocal();
      if (date.year == month.year && date.month == month.month) {
        photos.putIfAbsent(date.day, () => record.imageUrl);
      }
    }
    final today = DateTime.now();
    final days = DateTime(month.year, month.month + 1, 0).day;
    final currentMonth = today.year == month.year && today.month == month.month;
    final offset = DateTime(month.year, month.month).weekday % 7;
    final l10n = context.l10n;
    return ProfileAnalysisCard(
      title: l10n.profileCalendarTitle,
      trailing: l10n.profileCalendarRecordedDays(
        '${month.month}',
        photos.length,
      ),
      child: Table(
        children: [
          TableRow(
            children: [
              // 일요일(0)부터 토요일(6)까지.
              for (var weekday = 0; weekday < 7; weekday++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Center(
                    child: Text(
                      l10n.profileWeekdayShort('$weekday'),
                      style: DalmTypography.caption.copyWith(
                        color: DalmColors.textSecondary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          for (var start = 1 - offset; start <= days; start += 7)
            TableRow(
              children: [
                for (var day = start; day < start + 7; day++)
                  if (day < 1 || day > days)
                    const SizedBox.shrink()
                  else
                    _DayCell(
                      month: month.month,
                      day: day,
                      photoUrl: photos[day],
                      recorded: photos.containsKey(day),
                      future: currentMonth && day > today.day,
                    ),
              ],
            ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.month,
    required this.day,
    required this.photoUrl,
    required this.recorded,
    required this.future,
  });

  final int month;
  final int day;
  final String? photoUrl;
  final bool recorded;
  final bool future;

  bool get hasPhoto => photoUrl?.isNotEmpty ?? false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(3),
      child: AspectRatio(
        aspectRatio: 1,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // 사진이 없는 기록도 회색으로 채워 기록한 날임을 보인다.
              if (recorded) const ColoredBox(color: DalmColors.warmBorder),
              if (photoUrl case final url? when url.isNotEmpty)
                Image(
                  image: AuthenticatedNetworkImageProvider(
                    url,
                    size: DalmImageSize.thumb,
                  ),
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                  frameBuilder: dalmPhotoFade,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  color: Colors.black26,
                  colorBlendMode: BlendMode.darken,
                ),
              // 글씨를 크게 키워도 두 자리 날짜가 칸에서 잘리지 않게 한다.
              Padding(
                padding: const EdgeInsets.all(4),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$day',
                    semanticsLabel: recorded
                        ? l10n.profileCalendarDayRecorded('$month', day)
                        : l10n.profileCalendarDay('$month', day),
                    style: DalmTypography.body.copyWith(
                      fontSize: 15,
                      height: 1.2,
                      fontWeight: recorded ? FontWeight.w700 : FontWeight.w400,
                      color: recorded
                          ? (hasPhoto
                                ? DalmColors.textInverse
                                : DalmColors.textInk)
                          : future
                          ? DalmColors.textDisabled
                          : DalmColors.textPrimary,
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
}
