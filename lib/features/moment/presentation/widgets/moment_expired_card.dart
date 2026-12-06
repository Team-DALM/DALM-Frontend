import 'package:flutter/material.dart';

import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../domain/entities/moment_status.dart';
import '../../domain/entities/moment_summary.dart';

class MomentExpiredCard extends StatelessWidget {
  MomentExpiredCard({super.key, required this.moment, required this.onTap})
    : assert(moment.status == MomentStatus.expired);

  final MomentSummary moment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${moment.aiTitle ?? '지나간 순간'}, 7일 탐색 종료, 나의 기록으로 보관됨',
      child: Material(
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
                        image: AuthenticatedNetworkImageProvider(
                          moment.imageUrl,
                        ),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const ColoredBox(
                            color: DalmColors.surfaceMuted,
                            child: Center(
                              child: Icon(
                                Icons.image_outlined,
                                color: DalmColors.textDisabled,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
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
                          const SizedBox(height: 8),
                          Text(
                            moment.aiTitle ?? '기억에 남겨둔 순간',
                            style: DalmTypography.bodyBold,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '7일 탐색이 종료됐어요.',
                            style: DalmTypography.caption.copyWith(
                              color: DalmColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Divider(height: 1, color: DalmColors.border),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '나의 기록으로 보관됨',
                                  style: DalmTypography.caption.copyWith(
                                    color: DalmColors.secondaryAction,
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
    final date = moment.registeredAt.toLocal();
    return '${months[date.month - 1]} ${date.day.toString().padLeft(2, '0')} · 7 DAYS';
  }
}
