import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../../../core/widgets/dalm_photo_frame.dart';
import '../../../match/presentation/view_models/match_detail_view_model.dart';
import '../../domain/postcard_repository.dart';
import '../postcard_providers.dart';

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
    final date = card.sentAt.toLocal();
    final day = '${date.month}월 ${date.day}일';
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
      return Semantics(
        button: true,
        child: GestureDetector(
          onTap: onTap,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: _photo(first)),
                      if (second != null) ...[
                        const SizedBox(width: 1),
                        Expanded(child: _photo(second)),
                      ],
                    ],
                  ),
                ),
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xBC110E0B), Color(0x74100F0D)],
                        begin: Alignment.bottomLeft,
                        end: Alignment.topRight,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '새 엽서 도착 · $day',
                        style: DalmTypography.caption.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        hasTitle
                            ? '$name에서\n엽서가 왔어요'
                            : '${card.sender} 님에게서\n엽서가 왔어요',
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: DalmTypography.title.copyWith(
                          color: Colors.white,
                          fontSize: 21,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 30),
                      FilledButton(
                        onPressed: onTap,
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: DalmColors.textPrimary,
                          minimumSize: const Size(0, 42),
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                        ),
                        child: const Text(
                          '봉인을 뜯어 엽서 열기',
                          style: DalmTypography.bodyBold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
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
                      hasTitle ? name : '${thread.partnerName} 님',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DalmTypography.bodyBold,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      card.content,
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
                const Padding(
                  padding: EdgeInsets.only(right: 5),
                  child: Icon(
                    Icons.circle,
                    size: 7,
                    color: DalmColors.accentAction,
                    semanticLabel: '새 엽서',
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

  Widget _photo(String url) => url.isEmpty
      ? const ColoredBox(color: DalmColors.textSecondary)
      : DalmPhotoFrame(
          image: AuthenticatedNetworkImageProvider(url),
          borderRadius: BorderRadius.zero,
          excludeFromSemantics: true,
        );
}
