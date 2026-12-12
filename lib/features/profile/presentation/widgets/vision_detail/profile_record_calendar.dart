import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/authenticated_network_image_provider.dart';
import 'package:dalm/features/moment/data/providers/moment_data_providers.dart';
import 'package:dalm/features/moment/domain/entities/moment_summary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileRecordCalendar extends ConsumerWidget {
  const ProfileRecordCalendar({super.key, required this.month});
  final DateTime month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref.watch(currentMonthMomentsProvider);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DalmColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.calendar_month_outlined,
                size: 17,
                color: DalmColors.emotionalAccent,
              ),
              SizedBox(width: 8),
              Text('기록 달력', style: DalmTypography.bodyBold),
            ],
          ),
          const SizedBox(height: 8),
          records.when(
            loading: () => const LinearProgressIndicator(),
            error: (_, _) => TextButton(
              onPressed: () => ref.invalidate(currentMonthMomentsProvider),
              child: const Text('달력 다시 불러오기'),
            ),
            data: (page) => _days(page.items),
          ),
        ],
      ),
    );
  }

  Widget _days(List<MomentSummary> records) {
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
    var streak = 0;
    if (currentMonth) {
      var day = photos.containsKey(today.day) ? today.day : today.day - 1;
      while (photos.containsKey(day--)) {
        streak++;
      }
    }
    final offset = DateTime(month.year, month.month).weekday % 7;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${month.month}월 중 ${photos.length}일 기록했어요${streak > 0 ? ' · $streak일 연속' : ''}',
          style: DalmTypography.caption,
        ),
        const SizedBox(height: 12),
        Table(
          children: [
            TableRow(
              children: [
                for (final label in ['일', '월', '화', '수', '목', '금', '토'])
                  Center(child: Text(label, style: DalmTypography.caption)),
              ],
            ),
            for (var start = 1 - offset; start <= days; start += 7)
              TableRow(
                children: [
                  for (var day = start; day < start + 7; day++)
                    if (day < 1 || day > days)
                      const SizedBox.shrink()
                    else
                      Padding(
                        padding: const EdgeInsets.all(2),
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                ColoredBox(
                                  color: photos.containsKey(day)
                                      ? DalmColors.secondaryAction
                                      : currentMonth && day > today.day
                                      ? Colors.transparent
                                      : DalmColors.background,
                                ),
                                if (photos[day] case final url?
                                    when url.isNotEmpty)
                                  Image(
                                    image: AuthenticatedNetworkImageProvider(
                                      url,
                                    ),
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) =>
                                        const SizedBox.shrink(),
                                    color: Colors.black26,
                                    colorBlendMode: BlendMode.darken,
                                  ),
                                Center(
                                  child: Text(
                                    '$day',
                                    semanticsLabel:
                                        '${month.month}월 $day일${photos.containsKey(day) ? ', 기록 있음' : ''}',
                                    style: DalmTypography.caption.copyWith(
                                      color: photos.containsKey(day)
                                          ? Colors.white
                                          : DalmColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
