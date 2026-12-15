import 'package:dalm/core/formatters/dalm_date.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/moment_status.dart';
import '../../domain/entities/moment_summary.dart';

class MomentExpiredCard extends StatelessWidget {
  MomentExpiredCard({super.key, required this.moment, required this.onTap})
    : assert(moment.status == MomentStatus.expired);

  final MomentSummary moment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      button: true,
      label: l10n.momentExpiredCardSemantics(
        moment.aiTitle ?? l10n.momentExpiredCardFallbackTitle,
      ),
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
                          size: DalmImageSize.thumb,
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
                            l10n.momentExpiredCardDateLabel(
                              dalmMonthDay(moment.registeredAt),
                            ),
                            style: DalmTypography.caption.copyWith(
                              fontSize: 10,
                              color: DalmColors.secondaryAction,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            moment.aiTitle ?? l10n.momentKeptFallbackTitle,
                            style: DalmTypography.bodyBold,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.momentExpiredCardEnded,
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
                                  l10n.momentExpiredCardViewAgain,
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
}
