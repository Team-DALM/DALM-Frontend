import 'package:dalm/core/formatters/dalm_date.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../../../core/widgets/dalm_photo_frame.dart';
import '../../../match/presentation/view_models/match_detail_view_model.dart';
import '../../domain/postcard_repository.dart';
import '../postcard_providers.dart';
import '../../../../app/theme/dalm_radius.dart';

class PostcardThreadCard extends ConsumerWidget {
  const PostcardThreadCard({
    super.key,
    required this.thread,
    required this.onTap,
    this.title,
    this.unread,
  });
  final PostcardThread thread;
  final String? title;
  final Postcard? unread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = thread.matchId;
    final match = id == null
        ? null
        : ref.watch(matchDetailViewModelProvider(id)).value;
    final card = unread ?? thread.latest.postcard;
    final l10n = context.l10n;
    final day = dalmMonthDay(card.sentAt);
    final name = title?.trim();
    final hasTitle = name != null && name.isNotEmpty;
    final mine = match?.myPhoto;
    final other = match?.partnerPhoto;
    final first = mine == null
        ? card.thumbnailUrl
        : mine.deleted
        ? ''
        : mine.imageUrl;
    final second = other == null || other.deleted ? null : other.imageUrl;
    if (unread != null) {
      return PostcardHeroCard(
        photos: [first, ?second],
        caption: l10n.postcardNewArrivalCaption(day),
        title: hasTitle
            ? l10n.postcardArrivedFromScene(name)
            : l10n.postcardArrivedFromSender(card.sender),
        actionLabel: l10n.postcardOpenSealAction,
        onTap: onTap,
      );
    }
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: DalmColors.border)),
          ),
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              SizedBox(
                width: 58,
                height: 55,
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      top: 0,
                      width: 39,
                      height: 49,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: _photo(first),
                      ),
                    ),
                    if (second != null)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        width: 42,
                        height: 52,
                        child: Container(
                          padding: const EdgeInsets.all(1.5),
                          decoration: BoxDecoration(
                            color: DalmColors.background,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: _photo(second),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasTitle
                          ? name
                          : l10n.postcardThreadPartnerName(thread.partnerName),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DalmTypography.bodyBold,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      card.displayContent,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DalmTypography.caption.copyWith(
                        color: DalmColors.textWarm,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              if (thread.unreadIds.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: 5),
                  child: Icon(
                    Icons.circle,
                    size: 7,
                    color: DalmColors.accentAction,
                    semanticLabel: l10n.postcardNewBadge,
                  ),
                ),
              Text(
                day,
                style: DalmTypography.caption.copyWith(
                  color: DalmColors.textWarm,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _photo(String url) => _postcardPhoto(url);
}

Widget _postcardPhoto(String url) => url.isEmpty
    ? const ColoredBox(color: DalmColors.textSecondary)
    : DalmPhotoFrame(
        image: AuthenticatedNetworkImageProvider(
          url,
          size: DalmImageSize.thumb,
        ),
        borderRadius: BorderRadius.zero,
        excludeFromSemantics: true,
      );

/// 새로 도착한 엽서가 없을 때 엽서함 맨 위 자리를 지키는 카드.
///
/// [thread]가 있으면 가장 최근에 주고받은 장면을 어둡게 깔고,
/// 주고받은 엽서가 하나도 없으면([empty]) 먹색 바탕에 순간들로 가는 버튼을 둔다.
class PostcardQuietCard extends ConsumerWidget {
  const PostcardQuietCard({
    super.key,
    required this.thread,
    required this.empty,
    required this.replyCount,
    required this.onOpen,
    required this.onBrowseMoments,
  });

  /// 배경으로 쓸, 가장 최근에 주고받은 엽서.
  final PostcardThread? thread;

  /// 주고받은 엽서가 하나도 없는지.
  final bool empty;

  /// 내가 답장할 차례인 엽서 수.
  final int replyCount;
  final ValueChanged<PostcardThread> onOpen;
  final VoidCallback onBrowseMoments;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final thread = this.thread;
    final l10n = context.l10n;
    final detail = replyCount > 0
        ? l10n.postcardQuietReplyCount(replyCount)
        : l10n.postcardQuietWaitingDetail;
    if (empty) {
      return PostcardHeroCard(
        key: const Key('postcard-empty-card'),
        title: l10n.postcardEmptyTitle,
        detail: l10n.postcardEmptyDetail,
        actionLabel: l10n.postcardEmptyAction,
        onTap: onBrowseMoments,
      );
    }
    if (thread == null) {
      return PostcardHeroCard(
        key: const Key('postcard-quiet-card'),
        title: l10n.postcardQuietTitle,
        detail: detail,
      );
    }
    final id = thread.matchId;
    final match = id == null
        ? null
        : ref.watch(matchDetailViewModelProvider(id)).value;
    final mine = match?.myPhoto;
    final other = match?.partnerPhoto;
    final first = mine == null
        ? thread.latest.postcard.thumbnailUrl
        : mine.deleted
        ? ''
        : mine.imageUrl;
    final second = other == null || other.deleted ? null : other.imageUrl;
    return PostcardHeroCard(
      key: const Key('postcard-quiet-card'),
      photos: [first, ?second],
      dimmed: true,
      title: l10n.postcardQuietTitle,
      detail: detail,
      actionLabel: l10n.postcardQuietAction,
      onTap: () => onOpen(thread),
    );
  }
}

/// 엽서함 맨 위 큰 카드의 틀. 장면 위에 어두운 막을 깔고 글과 버튼을 올린다.
class PostcardHeroCard extends StatelessWidget {
  const PostcardHeroCard({
    super.key,
    this.caption,
    required this.title,
    this.detail,
    this.actionLabel,
    this.onTap,
    this.photos = const [],
    this.dimmed = false,
  });

  final String? caption;
  final String title;
  final String? detail;
  final String? actionLabel;
  final VoidCallback? onTap;

  /// 배경에 나란히 까는 장면 주소. 비어 있으면 먹색 바탕만 쓴다.
  final List<String> photos;

  /// 새 엽서가 아닐 때 장면을 한 단계 더 어둡게 한다.
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      child: GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            children: [
              Positioned.fill(
                child: photos.isEmpty
                    ? const ColoredBox(
                        color: DalmColors.primaryAction,
                        child: CustomPaint(painter: _EnvelopeFlapPainter()),
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final (index, photo) in photos.indexed) ...[
                            if (index > 0) const SizedBox(width: 1),
                            Expanded(child: _postcardPhoto(photo)),
                          ],
                        ],
                      ),
              ),
              if (photos.isNotEmpty)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: dimmed
                            ? const [Color(0xE0110E0B), Color(0xB0100F0D)]
                            : const [Color(0xBC110E0B), Color(0x74100F0D)],
                        begin: Alignment.bottomLeft,
                        end: Alignment.topRight,
                      ),
                    ),
                  ),
                ),
              ConstrainedBox(
                // 새 엽서 카드(머리글, 두 줄 제목, 버튼)의 높이에 맞춘다.
                constraints: const BoxConstraints(minHeight: 190),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (caption != null) ...[
                            Text(
                              caption!,
                              style: DalmTypography.caption.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                          ],
                          Text(
                            title,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: DalmTypography.title.copyWith(
                              color: Colors.white,
                              fontSize: 21,
                              height: 1.3,
                            ),
                          ),
                          if (detail != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              detail!,
                              style: DalmTypography.body.copyWith(
                                color: Colors.white.withValues(alpha: 0.78),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (actionLabel != null)
                        Padding(
                          padding: EdgeInsets.only(
                            top: detail == null ? 30 : 18,
                          ),
                          child: FilledButton(
                            onPressed: onTap,
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: DalmColors.textPrimary,
                              minimumSize: const Size(0, 42),
                              shape: DalmRadius.buttonShape,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                              ),
                            ),
                            child: Text(
                              actionLabel!,
                              style: DalmTypography.bodyBold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 장면이 없는 카드 바탕에 긋는 봉투 덮개 선.
class _EnvelopeFlapPainter extends CustomPainter {
  const _EnvelopeFlapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final tip = Offset(size.width / 2, size.height * 0.56);
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(tip.dx, tip.dy)
        ..lineTo(size.width, 0),
      paint,
    );
  }

  @override
  bool shouldRepaint(_EnvelopeFlapPainter oldDelegate) => false;
}
