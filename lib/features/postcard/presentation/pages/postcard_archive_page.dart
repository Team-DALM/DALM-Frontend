import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_app_bar.dart';
import '../../../../core/widgets/dalm_photo_frame.dart';
import '../../domain/postcard_repository.dart';
import '../postcard_providers.dart';

class PostcardArchivePage extends StatelessWidget {
  const PostcardArchivePage({super.key, required this.onOpen});

  final void Function(String id, PostcardFolder folder) onOpen;

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Scaffold(
      backgroundColor: DalmColors.background,
      appBar: const DalmAppBar(title: 'DALM'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: Text('엽서 보관함', style: DalmTypography.serifHeadline),
          ),
          const TabBar(
            labelColor: DalmColors.textPrimary,
            unselectedLabelColor: DalmColors.textSecondary,
            indicatorColor: DalmColors.secondaryAction,
            dividerColor: Colors.transparent,
            tabs: [
              Tab(text: '받은 엽서'),
              Tab(text: '보낸 엽서'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                for (final folder in PostcardFolder.values)
                  _PostcardList(folder: folder, onOpen: onOpen),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _PostcardList extends ConsumerStatefulWidget {
  const _PostcardList({required this.folder, required this.onOpen});

  final PostcardFolder folder;
  final void Function(String, PostcardFolder) onOpen;

  @override
  ConsumerState<_PostcardList> createState() => _PostcardListState();
}

class _PostcardListState extends ConsumerState<_PostcardList>
    with AutomaticKeepAliveClientMixin {
  bool _loadingMore = false;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final provider = postcardFolderProvider(widget.folder);
    final state = ref.watch(provider);
    final received = widget.folder == PostcardFolder.received;

    return RefreshIndicator(
      onRefresh: () async {
        try {
          ref.invalidate(provider);
          await ref.read(provider.future);
        } catch (_) {
          // 조회 실패는 목록의 재시도 화면에서 표시한다.
        }
      },
      child: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          children: [
            const Text('엽서를 불러오지 못했어요.'),
            TextButton(
              onPressed: () => ref.invalidate(provider),
              child: const Text('다시 시도'),
            ),
          ],
        ),
        data: (page) => ListView(
          key: PageStorageKey(widget.folder),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            if (page.items.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 72),
                child: Column(
                  children: [
                    const Icon(
                      Icons.mail_outline,
                      color: DalmColors.secondaryAction,
                      size: 32,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      received ? '아직 받은 엽서가 없어요.' : '아직 보낸 엽서가 없어요.',
                      style: DalmTypography.bodyBold,
                    ),
                  ],
                ),
              ),
            for (final postcard in page.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _PostcardCard(
                  postcard: postcard,
                  received: received,
                  onTap: () => widget.onOpen(postcard.id, widget.folder),
                ),
              ),
            if (page.nextCursor != null)
              TextButton(
                onPressed: _loadingMore ? null : _loadMore,
                child: Text(_loadingMore ? '불러오는 중…' : '엽서 더 보기'),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _loadMore() async {
    setState(() => _loadingMore = true);
    try {
      await ref.read(postcardFolderProvider(widget.folder).notifier).loadMore();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('다음 엽서를 불러오지 못했어요.')));
      }
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }
}

class _PostcardCard extends StatelessWidget {
  const _PostcardCard({
    required this.postcard,
    required this.received,
    required this.onTap,
  });

  final Postcard postcard;
  final bool received;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final unread = received && !postcard.isRead;
    final date = MaterialLocalizations.of(context)
        .formatShortDate(postcard.sentAt.toLocal());
    return Material(
      color: DalmColors.surface,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              SizedBox(
                width: 62,
                child: DalmPhotoFrame(
                  image: AuthenticatedNetworkImageProvider(
                    postcard.thumbnailUrl,
                  ),
                  excludeFromSemantics: true,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      unread ? '새 엽서 · $date' : date,
                      style: DalmTypography.caption.copyWith(
                        color: unread
                            ? DalmColors.secondaryAction
                            : DalmColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      received
                          ? '${postcard.sender} 님에게서'
                          : '${postcard.receiver} 님에게',
                      style: DalmTypography.bodyBold,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      postcard.content,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: DalmTypography.body,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: DalmColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
