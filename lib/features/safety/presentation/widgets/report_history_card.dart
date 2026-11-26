import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/features/safety/presentation/widgets/report_status_badge.dart';
import 'package:flutter/material.dart';

class ReportHistoryItem {
  const ReportHistoryItem({
    required this.id,
    required this.receivedAt,
    required this.reason,
    required this.status,
  });

  final String id;
  final String receivedAt;
  final String reason;
  final ReportHistoryStatus status;
}

class ReportHistoryCard extends StatelessWidget {
  const ReportHistoryCard({
    super.key,
    required this.item,
    required this.onTap,
  });

  final ReportHistoryItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${item.reason}, ${item.status.label}',
      child: Material(
        color: DalmColors.surface,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(9),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const _HiddenPhotoThumbnail(),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${item.id} · ${item.receivedAt} 접수',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DalmTypography.caption.copyWith(
                          fontSize: 8,
                          color: DalmColors.secondaryAction,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        item.reason,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: DalmTypography.bodyBold.copyWith(
                          fontSize: 11,
                          color: DalmColors.textInk,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: DalmColors.textWarm,
                          ),
                          const SizedBox(width: 10),
                          ReportStatusBadge(status: item.status),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HiddenPhotoThumbnail extends StatelessWidget {
  const _HiddenPhotoThumbnail();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        color: DalmColors.surfaceMuted,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/icons/report_photo_hidden.png',
            width: 34,
            height: 34,
          ),
          const SizedBox(height: 4),
          Text(
            '숨김 처리',
            style: DalmTypography.caption.copyWith(
              fontSize: 7,
              color: DalmColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
