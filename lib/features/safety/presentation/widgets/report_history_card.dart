import 'package:dalm/l10n/l10n.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/features/safety/presentation/widgets/report_status_badge.dart';
import 'package:dalm/features/safety/presentation/widgets/safety_row.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

class ReportHistoryItem {
  const ReportHistoryItem({
    required this.id,
    required this.displayId,
    required this.receivedAt,
    required this.reason,
    required this.status,
  });

  final String id;
  final String displayId;
  final String receivedAt;
  final String reason;
  final ReportHistoryStatus status;
}

class ReportHistoryCard extends StatelessWidget {
  const ReportHistoryCard({super.key, required this.item, required this.onTap});

  final ReportHistoryItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final statusLabel = item.status.label(l10n);
    return Semantics(
      button: true,
      label: l10n.safetyReportHistoryCardSemantic(item.reason, statusLabel),
      child: SafetyRow(
        onTap: onTap,
        child: Row(
          children: [
            const _HiddenPhotoThumbnail(),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.reason,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DalmTypography.body.copyWith(
                      fontSize: 15,
                      color: DalmColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.safetyReportHistoryMeta(
                      item.displayId,
                      item.receivedAt,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DalmTypography.caption.copyWith(
                      color: DalmColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // 알약 배지 대신 색 글자로만 상태를 적는다.
            Text(
              statusLabel,
              style: DalmTypography.caption.copyWith(
                color: item.status.color,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              CupertinoIcons.chevron_right,
              size: 15,
              color: DalmColors.textWarm,
            ),
          ],
        ),
      ),
    );
  }
}

class _HiddenPhotoThumbnail extends StatelessWidget {
  const _HiddenPhotoThumbnail();

  @override
  Widget build(BuildContext context) {
    // 신고한 사진은 숨겨져 있어 그림 대신 숨김 표시를 둔다.
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: DalmColors.surfaceMuted,
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: Image.asset(
        'assets/icons/report_photo_hidden.png',
        width: 28,
        height: 28,
        semanticLabel: context.l10n.safetyReportHistoryHiddenLabel,
      ),
    );
  }
}
