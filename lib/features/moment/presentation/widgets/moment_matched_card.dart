import 'package:flutter/material.dart';

import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../domain/entities/moment_summary.dart';

class MomentMatchedCard extends StatelessWidget {
  const MomentMatchedCard({
    super.key,
    required this.moment,
    required this.onTap,
  });

  final MomentSummary moment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (moment.postcardStatus) {
      MomentPostcardStatus.received => ('새 엽서가 도착했어요', DalmColors.destructive),
      MomentPostcardStatus.sent => ('내가 엽서를 보냈어요', DalmColors.emotionalAccent),
      MomentPostcardStatus.notSent => (
        '엽서 한 장을 건네보세요',
        DalmColors.secondaryAction,
      ),
      MomentPostcardStatus.waiting => (
        '상대의 엽서를 기다리는 중',
        DalmColors.textSecondary,
      ),
      MomentPostcardStatus.receivedRead => (
        '받은 엽서를 보관했어요',
        DalmColors.secondaryAction,
      ),
      MomentPostcardStatus.blocked => (
        '지금은 엽서를 보낼 수 없어요',
        DalmColors.textSecondary,
      ),
      null => ('엽서를 확인해 보세요', DalmColors.secondaryAction),
    };
    return Material(
      color: DalmColors.surface,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 92,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(7),
                    child: Image(
                      image: AuthenticatedNetworkImageProvider(moment.imageUrl),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const ColoredBox(
                            color: DalmColors.surfaceMuted,
                            child: Center(
                              child: Icon(
                                Icons.image_outlined,
                                color: DalmColors.textDisabled,
                              ),
                            ),
                          ),
                    ),
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _dateLabel(),
                          style: DalmTypography.caption.copyWith(
                            fontSize: 10,
                            color: DalmColors.secondaryAction,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          moment.aiTitle ?? '닮은 순간을 발견했어요.',
                          style: DalmTypography.bodyBold,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          label,
                          style: DalmTypography.caption.copyWith(
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Divider(height: 1, color: DalmColors.border),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '평행한 순간 보기',
                                style: DalmTypography.caption.copyWith(
                                  color: DalmColors.textSecondary,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              size: 22,
                              color: DalmColors.textSecondary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _dateLabel() {
    const months = [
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
    final date = (moment.matchedAt ?? moment.registeredAt).toLocal();
    final now = DateTime.now();
    final days = DateTime.utc(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime.utc(date.year, date.month, date.day)).inDays;
    final relative = days <= 0
        ? 'TODAY'
        : days == 1
        ? '1 DAY AGO'
        : '$days DAYS AGO';
    return '${months[date.month - 1]} ${date.day.toString().padLeft(2, '0')} · $relative';
  }
}
