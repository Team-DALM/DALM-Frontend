import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_app_bar.dart';
import '../../../../core/widgets/dalm_photo_frame.dart';
import '../../../../core/widgets/dalm_button.dart';
import '../../../../core/widgets/dalm_photo_pair.dart';
import '../../../match/presentation/view_models/match_detail_view_model.dart';
import '../../domain/postcard_repository.dart';
import '../postcard_providers.dart';

class PostcardDetailPage extends ConsumerStatefulWidget {
  const PostcardDetailPage({
    super.key,
    required this.postcardKey,
    this.onOpenMatch,
  });

  final PostcardDetailKey postcardKey;
  final ValueChanged<String>? onOpenMatch;

  @override
  ConsumerState<PostcardDetailPage> createState() => _PostcardDetailPageState();
}

class _PostcardDetailPageState extends ConsumerState<PostcardDetailPage> {
  bool _readRequested = false;
  bool _readFailed = false;

  Future<void> _markRead() async {
    if (_readRequested) return;
    setState(() {
      _readRequested = true;
      _readFailed = false;
    });
    try {
      await ref.read(markPostcardReadProvider)(widget.postcardKey.id);
    } catch (_) {
      if (!mounted) return;
      setState(() => _readFailed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = postcardDetailProvider(widget.postcardKey);
    final detail = ref.watch(provider);
    ref.listen(provider, (_, next) {
      if (widget.postcardKey.folder != PostcardFolder.received ||
          next.asData?.value.isRead != false ||
          _readRequested) {
        return;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _markRead();
      });
    });
    final folder = widget.postcardKey.folder;
    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: switch (folder) {
          PostcardFolder.received => '받은 엽서',
          PostcardFolder.sent => '보낸 엽서',
          null => '엽서',
        },
        showBackButton: true,
      ),
      body: SafeArea(
        top: false,
        child: detail.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('엽서를 불러오지 못했어요.'),
                TextButton(
                  onPressed: () => ref.invalidate(provider),
                  child: const Text('다시 시도'),
                ),
              ],
            ),
          ),
          data: (postcard) => ListView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 36),
            children: [
              _PostcardPhotos(postcard: postcard),
              const SizedBox(height: 24),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: DalmColors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        folder == PostcardFolder.sent
                            ? '${postcard.receiver} 님에게'
                            : '${postcard.sender} 님에게서',
                        style: DalmTypography.bodyBold,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        MaterialLocalizations.of(context)
                            .formatFullDate(postcard.sentAt.toLocal()),
                        style: DalmTypography.caption.copyWith(
                          color: DalmColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Divider(color: DalmColors.border),
                      const SizedBox(height: 14),
                      SelectableText(
                        postcard.content,
                        style: DalmTypography.serifBody,
                      ),
                    ],
                  ),
                ),
              ),
              if (postcard.matchId case final id?
                  when widget.onOpenMatch != null) ...[
                const SizedBox(height: 24),
                DalmButton(
                  label: '평행한 순간 다시 보기',
                  variant: DalmButtonVariant.secondary,
                  onPressed: () => widget.onOpenMatch!(id),
                ),
              ],
              if (_readFailed)
                TextButton(
                  onPressed: () {
                    _readRequested = false;
                    _markRead();
                  },
                  child: const Text('읽음 처리 다시 시도'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PostcardPhotos extends ConsumerWidget {
  const _PostcardPhotos({required this.postcard});

  final Postcard postcard;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = postcard.matchId;
    final match = id == null
        ? null
        : ref.watch(matchDetailViewModelProvider(id)).asData?.value;
    if (match != null) {
      return DalmPhotoPair(
        leftImage: AuthenticatedNetworkImageProvider(match.myImageUrl),
        rightImage: AuthenticatedNetworkImageProvider(match.partnerImageUrl),
        status: DalmPhotoPairStatus.revealed,
        imageAspectRatio: 2 / 3,
      );
    }
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 240),
        child: DalmPhotoFrame(
          image: AuthenticatedNetworkImageProvider(postcard.thumbnailUrl),
          semanticLabel: '엽서에 연결된 사진',
        ),
      ),
    );
  }
}
