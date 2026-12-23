import 'package:dalm/core/formatters/dalm_date.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_photo_pair.dart';
import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../domain/entities/home_recent_match.dart';

/// 사용자가 아직 확인하지 않은 가장 최근 매칭을 보여주는 영역입니다.
class HomeRecentMatchSection extends StatelessWidget {
  const HomeRecentMatchSection({
    super.key,
    required this.match,
    required this.unviewedMatchCount,
    required this.onTap,
  });

  final HomeRecentMatch match;
  final int unviewedMatchCount;
  final VoidCallback onTap;

  static const double _cardRadius = 10;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = match.aiTitle ?? l10n.commonFoundMoment;
    return MediaQuery.withNoTextScaling(
      child: Semantics(
        button: true,
        label: l10n.homeRecentMatchSemantics(title),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  l10n.homeRecentMatchFoundStamp(dalmDaysAgo(match.matchedAt)),
                  style: DalmTypography.caption.copyWith(
                    fontSize: 10,
                    letterSpacing: 0.2,
                    color: DalmColors.destructive,
                  ),
                ),
                const Spacer(),
                if (unviewedMatchCount > 1)
                  Text(
                    l10n.homeRecentMatchNewCount(unviewedMatchCount),
                    style: DalmTypography.caption.copyWith(
                      color: DalmColors.secondaryAction,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: DalmTypography.serifHeadline.copyWith(
                color: DalmColors.textPrimary,
              ),
            ),
            const SizedBox(height: 18),
            Material(
              color: DalmColors.surface,
              borderRadius: BorderRadius.circular(_cardRadius),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      DalmPhotoPair(
                        leftImage: AuthenticatedNetworkImageProvider(
                          match.myImageUrl,
                          size: DalmImageSize.medium,
                        ),
                        rightImage: AuthenticatedNetworkImageProvider(
                          match.partnerImageUrl,
                          size: DalmImageSize.medium,
                        ),
                        status: DalmPhotoPairStatus.hidden,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(
                            dalmMonthDay(match.matchedAt),
                            style: DalmTypography.caption.copyWith(
                              fontSize: 10,
                              color: DalmColors.secondaryAction,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            l10n.homeOpenSimilarMoment,
                            style: DalmTypography.bodyBold.copyWith(
                              fontSize: 12,
                              color: DalmColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            CupertinoIcons.arrow_right,
                            size: 16,
                            color: DalmColors.textPrimary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
