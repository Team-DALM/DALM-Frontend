import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../../../core/widgets/dalm_photo_frame.dart';
import '../../../../core/widgets/dalm_progress_indicator.dart';
import '../../../match/presentation/view_models/match_detail_view_model.dart';
import '../../domain/entities/moment_status.dart';
import '../../domain/entities/moment_summary.dart';

import '../moment_date.dart';
import '../../../../app/theme/dalm_radius.dart';

class MomentGalleryTile extends StatelessWidget {
  const MomentGalleryTile({
    super.key,
    required this.item,
    required this.onTap,
    this.thumbnail = false,
  });
  final MomentSummary item;
  final VoidCallback onTap;
  final bool thumbnail;

  @override
  Widget build(BuildContext context) {
    final matched = item.status == MomentStatus.matched;
    final searching = item.status == MomentStatus.searching;
    final date = momentDate(item.registeredAt);
    final days = item.remainingDays?.clamp(1, 7);
    final dayLabel = '${date.month}월 ${date.day}일';
    final title = item.aiTitle ?? (matched ? '닮은 순간' : '기록한 장면');
    final showTitle = matched || searching;
    final label = switch (item.postcardStatus) {
      MomentPostcardStatus.received => '새 엽서',
      MomentPostcardStatus.sent => '보낸 엽서',
      MomentPostcardStatus.notSent => '엽서 쓰기',
      MomentPostcardStatus.waiting => '기다리는 중',
      MomentPostcardStatus.receivedRead => '받은 엽서',
      _ => null,
    };
    return Semantics(
      button: true,
      label:
          '$dayLabel, $title${searching && days != null ? ', $days일 남음' : ''}${matched && label != null ? ', $label' : ''}',
      child: ExcludeSemantics(
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(thumbnail ? 11 : 16),
                child: AspectRatio(
                  aspectRatio: matched ? 8 / 5 : 4 / 5,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: _Photo(item.imageUrl)),
                          if (matched && item.matchId != null) ...[
                            const SizedBox(width: 1),
                            Expanded(child: _PartnerPhoto(item.matchId!)),
                          ],
                        ],
                      ),
                      if (!thumbnail) ...[
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Color(0x11000000),
                                Color(0xD9000000),
                              ],
                              stops: [0, .39, 1],
                            ),
                          ),
                        ),
                        if (matched && label != null)
                          Positioned(
                            top: 10,
                            left: 10,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: DalmRadius.small,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                child: Text(
                                  label,
                                  style: DalmTypography.caption.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        Positioned(
                          left: showTitle ? 12 : 7,
                          right: 7,
                          bottom: showTitle ? 12 : 8,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  searching && days != null
                                      ? '$dayLabel · ${8 - days}일째'
                                      : dayLabel,
                                  style: DalmTypography.caption.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (showTitle) ...[
                                const SizedBox(height: 3),
                                Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DalmTypography.title.copyWith(
                                    fontSize: matched ? 17 : 15,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (searching && days != null) ...[
                const SizedBox(height: 9),
                Row(
                  children: [
                    Expanded(
                      child: DalmProgressIndicator.linear(currentDay: 8 - days),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '$days일 남음',
                      style: DalmTypography.caption.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo(this.url);
  final String url;
  @override
  Widget build(BuildContext context) => DalmPhotoFrame(
    image: AuthenticatedNetworkImageProvider(url),
    borderRadius: BorderRadius.zero,
    excludeFromSemantics: true,
  );
}

class _PartnerPhoto extends ConsumerWidget {
  const _PartnerPhoto(this.id);
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photo = ref
        .watch(matchDetailViewModelProvider(id))
        .value
        ?.partnerPhoto;
    if (photo == null || photo.deleted || photo.imageUrl.isEmpty) {
      return const ColoredBox(
        color: DalmColors.border,
        child: Center(
          child: Icon(Icons.image_outlined, color: DalmColors.textSecondary),
        ),
      );
    }
    return _Photo(photo.imageUrl);
  }
}
