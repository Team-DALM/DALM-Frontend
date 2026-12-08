import 'package:dalm/core/widgets/dalm_loading_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../../../core/widgets/dalm_app_bar.dart';
import '../../../../core/widgets/dalm_photo_frame.dart';
import '../../domain/postcard_repository.dart';
import '../postcard_providers.dart';

class PostcardArchivePage extends ConsumerWidget {
  const PostcardArchivePage({super.key, required this.onOpen});

  final ValueChanged<PostcardThread> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final archive = ref.watch(postcardArchiveProvider);
    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: const DalmAppBar(title: 'DALM', infoLabel: '나의 엽서함'),
      body: RefreshIndicator(
        onRefresh: () async {
          try {
            ref.invalidate(postcardArchiveProvider);
            await ref.read(postcardArchiveProvider.future);
          } catch (_) {
            // The error state below provides a retry action.
          }
        },
        child: archive.when(
          loading: () =>
              const DalmLoadingSkeleton(DalmLoadingLayout.postcardArchive),
          error: (_, _) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24),
            children: [
              const Text('엽서를 불러오지 못했어요.'),
              TextButton(
                onPressed: () => ref.invalidate(postcardArchiveProvider),
                child: const Text('다시 시도'),
              ),
            ],
          ),
          data: (data) => ListView.separated(
            key: const PageStorageKey('postcard-threads'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            itemCount:
                data.threads.length +
                (data.hasMore || data.threads.isEmpty ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (index == data.threads.length && data.hasMore) {
                return TextButton(
                  onPressed: data.loadingMore
                      ? null
                      : () => ref
                            .read(postcardArchiveProvider.notifier)
                            .loadMore(),
                  child: Text(
                    data.loadingMore
                        ? '엽서를 불러오는 중…'
                        : data.hasError
                        ? '불러오지 못한 엽서 다시 시도'
                        : '이전 엽서 더 보기',
                  ),
                );
              }
              if (data.threads.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.only(top: 72),
                  child: Column(
                    children: [
                      Icon(
                        Icons.mail_outline,
                        color: DalmColors.secondaryAction,
                        size: 32,
                      ),
                      SizedBox(height: 16),
                      Text('아직 주고받은 엽서가 없어요.', style: DalmTypography.bodyBold),
                    ],
                  ),
                );
              }
              final thread = data.threads[index];
              return _PostcardCard(thread: thread, onTap: () => onOpen(thread));
            },
          ),
        ),
      ),
    );
  }
}

class _PostcardCard extends StatelessWidget {
  const _PostcardCard({required this.thread, required this.onTap});

  final PostcardThread thread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final postcard = thread.latest.postcard;
    final received = thread.latest.folder == PostcardFolder.received;
    final unread = thread.unreadIds.isNotEmpty;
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
                      '${thread.partnerName} 님',
                      style: DalmTypography.bodyBold,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${received ? '받음' : '보냄'} · ${postcard.content}',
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
