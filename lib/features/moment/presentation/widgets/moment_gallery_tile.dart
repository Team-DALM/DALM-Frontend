import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../../../core/widgets/dalm_photo_frame.dart';
import '../../../../core/widgets/dalm_progress_indicator.dart';
import '../../../../l10n/l10n.dart';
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
    // 큰 카드는 화면 폭 가까이 차므로 축소본 중 큰 것을, 작은 칸은 작은 것을 받는다.
    final photoSize = thumbnail ? DalmImageSize.thumb : DalmImageSize.medium;
    final matched = item.status == MomentStatus.matched;
    final searching = item.status == MomentStatus.searching;
    final date = momentDate(item.registeredAt);
    final days = item.remainingDays?.clamp(1, 7);
    final l10n = context.l10n;
    final dayLabel = l10n.dateMonthDay('${date.month}', date.day);
    final title =
        item.aiTitle ??
        (matched
            ? l10n.momentGalleryMatchedFallbackTitle
            : l10n.momentGalleryRecordedFallbackTitle);
    final showTitle = matched || searching;
    final label = switch (item.postcardStatus) {
      MomentPostcardStatus.received => l10n.momentGalleryPostcardNew,
      MomentPostcardStatus.sent => l10n.commonSentPostcard,
      MomentPostcardStatus.notSent => l10n.commonWritePostcard,
      MomentPostcardStatus.waiting => l10n.momentGalleryPostcardWaiting,
      MomentPostcardStatus.receivedRead => l10n.commonReceivedPostcard,
      _ => null,
    };
    final String semanticLabel;
    if (searching && days != null) {
      semanticLabel = l10n.momentGallerySemanticsSearching(
        dayLabel,
        title,
        days,
      );
    } else if (matched && label != null) {
      semanticLabel = l10n.momentGallerySemanticsPostcard(
        dayLabel,
        title,
        label,
      );
    } else {
      semanticLabel = l10n.momentGallerySemantics(dayLabel, title);
    }
    return Semantics(
      button: true,
      label: semanticLabel,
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
                          Expanded(
                            child: _Photo(item.imageUrl, size: photoSize),
                          ),
                          if (matched && item.matchId != null) ...[
                            const SizedBox(width: 1),
                            Expanded(
                              child: _PartnerPhoto(
                                item.matchId!,
                                size: photoSize,
                              ),
                            ),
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
                                      ? l10n.momentDateWithDay(
                                          dayLabel,
                                          8 - days,
                                        )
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
                      l10n.commonDaysLeft(days),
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
  const _Photo(this.url, {required this.size});
  final String url;
  final DalmImageSize size;
  @override
  Widget build(BuildContext context) => DalmPhotoFrame(
    image: AuthenticatedNetworkImageProvider(url, size: size),
    borderRadius: BorderRadius.zero,
    excludeFromSemantics: true,
  );
}

class _PartnerPhoto extends ConsumerWidget {
  const _PartnerPhoto(this.id, {required this.size});
  final String id;
  final DalmImageSize size;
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
    return _Photo(photo.imageUrl, size: size);
  }
}
