import 'package:flutter/material.dart';

import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_photo_frame.dart';
import '../../../../core/widgets/dalm_progress_indicator.dart';
import '../../domain/entities/moment_status.dart';
import '../../domain/entities/moment_summary.dart';
import 'moment_photo_date_badge.dart';

class MomentExpiredDetailContent extends StatelessWidget {
  MomentExpiredDetailContent({super.key, required this.moment})
    : assert(moment.status == MomentStatus.expired);

  final MomentSummary moment;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'SEARCH ENDED · 07 DAYS',
            style: DalmTypography.caption.copyWith(
              color: DalmColors.secondaryAction,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            '이번에는 평행한 순간을\n만나지 못했어요.',
            style: DalmTypography.serifHeadline,
          ),
          const SizedBox(height: 48),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: DalmPhotoFrame(
              image: AuthenticatedNetworkImageProvider(moment.imageUrl),
              semanticLabel: moment.aiTitle ?? '내가 남긴 사진',
              overlay: MomentPhotoDateBadge(
                date: moment.registeredAt,
                singleLine: true,
              ),
            ),
          ),
          const SizedBox(height: 48),
          Semantics(
            label: '7일 탐색 종료, 매칭되지 않음',
            child: const DalmProgressIndicator.daily(
              currentDay: 7,
              isComplete: true,
            ),
          ),
          const SizedBox(height: 24),
          const _SearchResultCard(),
        ],
      ),
    );
  }
}

class _SearchResultCard extends StatelessWidget {
  const _SearchResultCard();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: DalmColors.surface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '탐색 결과',
                  style: DalmTypography.caption.copyWith(
                    color: DalmColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Text(
                    '매칭되지 않음',
                    textAlign: TextAlign.right,
                    style: DalmTypography.bodyBold,
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1, color: DalmColors.border),
            ),
            const Text(
              '그래도 이 장면은 당신의 하루로 남아 있어요.',
              style: DalmTypography.bodyBold,
            ),
            const SizedBox(height: 10),
            Text(
              '나의 순간들에 자동으로 보관됐어요.',
              style: DalmTypography.caption.copyWith(
                fontSize: 10,
                color: DalmColors.secondaryAction,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
