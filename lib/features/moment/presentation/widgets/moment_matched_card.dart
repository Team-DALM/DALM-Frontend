import 'package:dalm/core/formatters/dalm_date.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../l10n/l10n.dart';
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
    final l10n = context.l10n;
    final date = moment.matchedAt ?? moment.registeredAt;
    final (label, color) = switch (moment.postcardStatus) {
      MomentPostcardStatus.received => (
        l10n.momentMatchedCardPostcardReceived,
        DalmColors.destructive,
      ),
      MomentPostcardStatus.sent => (
        l10n.momentMatchedCardPostcardSent,
        DalmColors.emotionalAccent,
      ),
      MomentPostcardStatus.notSent => (
        l10n.momentMatchedCardPostcardNotSent,
        DalmColors.secondaryAction,
      ),
      MomentPostcardStatus.waiting => (
        l10n.momentMatchedCardPostcardWaiting,
        DalmColors.textSecondary,
      ),
      MomentPostcardStatus.receivedRead => (
        l10n.momentMatchedCardPostcardReceivedRead,
        DalmColors.secondaryAction,
      ),
      MomentPostcardStatus.blocked => (
        l10n.momentMatchedCardPostcardBlocked,
        DalmColors.textSecondary,
      ),
      null => (
        l10n.momentMatchedCardPostcardUnknown,
        DalmColors.secondaryAction,
      ),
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
                      image: AuthenticatedNetworkImageProvider(
                        moment.imageUrl,
                        size: DalmImageSize.thumb,
                      ),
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
                          l10n.momentMatchedCardDateLabel(
                            dalmMonthDay(date),
                            dalmDaysAgo(date),
                          ),
                          style: DalmTypography.caption.copyWith(
                            fontSize: 10,
                            color: DalmColors.secondaryAction,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          moment.aiTitle ?? l10n.commonFoundMoment,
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
                                l10n.momentMatchedCardView,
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
}
