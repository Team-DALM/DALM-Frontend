import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_loading_skeleton.dart';
import '../../../moment/data/providers/moment_data_providers.dart';
import '../../../moment/domain/entities/moment_status.dart';
import '../../../moment/domain/entities/moment_summary.dart';
import '../../domain/postcard_repository.dart';
import '../postcard_providers.dart';
import '../widgets/postcard_thread_card.dart';

import 'package:dalm/core/widgets/dalm_refresh.dart';
import 'package:dalm/core/widgets/dalm_entrance.dart';
import 'package:dalm/core/widgets/dalm_tab_header.dart';
import 'package:dalm/l10n/l10n.dart';

// 엽서 목록에는 장면 제목과 발송 권한이 없다. 순간들 탭의 연월 필터와 독립적으로 조회한다.
final _matchedMoments = FutureProvider.autoDispose((ref) async {
  ref.watch(
    postcardArchiveProvider.select(
      (s) => s.value?.threads.firstOrNull?.latest.postcard.id,
    ),
  );
  final page = await ref
      .watch(momentRepositoryProvider)
      .getMoments(status: MomentStatus.matched, size: 50);
  return {
    for (final item in page.items)
      if (item.matchId != null) item.matchId!: item,
  };
}, retry: (_, _) => null);

class PostcardArchivePage extends ConsumerWidget {
  const PostcardArchivePage({
    super.key,
    required this.onOpen,
    required this.onOpenUnread,
    required this.onBrowseMoments,
  });
  final ValueChanged<PostcardThread> onOpen;
  final ValueChanged<String> onOpenUnread;

  /// 주고받은 엽서가 없을 때 순간들로 보낸다.
  final VoidCallback onBrowseMoments;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final archive = ref.watch(postcardArchiveProvider);
    final data = archive.value;
    final threads = data?.threads ?? const <PostcardThread>[];
    final matches = threads.isEmpty ? null : ref.watch(_matchedMoments).value;
    final reply = <PostcardThread>[];
    final waiting = <PostcardThread>[];
    PostcardThread? featured;
    Postcard? newest;
    for (final thread in threads) {
      for (final message in thread.messages) {
        final card = message.postcard;
        if (message.folder == PostcardFolder.received &&
            !card.isRead &&
            (newest == null || card.sentAt.isAfter(newest.sentAt))) {
          newest = card;
          featured = thread;
        }
      }
    }
    for (final thread in threads) {
      if (thread == featured && thread.latest.postcard.id == newest?.id) {
        continue;
      }
      final status = matches?[thread.matchId]?.postcardStatus;
      if (status == MomentPostcardStatus.blocked && thread.unreadIds.isEmpty) {
        continue;
      }
      final mine = switch (status) {
        MomentPostcardStatus.notSent ||
        MomentPostcardStatus.received ||
        MomentPostcardStatus.receivedRead => true,
        MomentPostcardStatus.waiting || MomentPostcardStatus.sent => false,
        _ => thread.latest.folder == PostcardFolder.received,
      };
      (mine ? reply : waiting).add(thread);
    }
    // 새 엽서가 없을 때 맨 위 카드에 깔 장면. 목록에 보이는 것 중 가장 최근 것을 쓴다.
    PostcardThread? recent;
    for (final thread in [...reply, ...waiting]) {
      if (recent == null ||
          thread.latest.postcard.sentAt.isAfter(
            recent.latest.postcard.sentAt,
          )) {
        recent = thread;
      }
    }
    final l10n = context.l10n;
    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 4),
      child: Text(title, style: DalmTypography.title),
    );
    Widget row(PostcardThread thread) => PostcardThreadCard(
      key: ValueKey(thread.matchId ?? thread.latest.postcard.id),
      thread: thread,
      title: matches?[thread.matchId]?.aiTitle,
      onTap: () => onOpen(thread),
    );
    // 앱 바가 없는 화면이라 상태 바 글자색을 직접 정한다.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: DalmColors.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DalmTabHeader(title: l10n.postcardArchiveTitle),
              Expanded(
                child: DalmRefresh(
                  onRefresh: () async {
                    ref.invalidate(_matchedMoments);
                    try {
                      ref.invalidate(postcardArchiveProvider);
                      await ref.read(postcardArchiveProvider.future);
                    } catch (_) {
                      // 목록에 재시도 버튼을 표시한다.
                    }
                  },
                  child: DalmEntrance(
                    // 로딩이 끝나 내용이 뜰 때 한 번 더 떠오르게 한다.
                    key: ValueKey(data == null),
                    child: data == null && archive.isLoading
                        ? const DalmLoadingSkeleton(
                            DalmLoadingLayout.postcardArchive,
                          )
                        : ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: EdgeInsets.fromLTRB(
                              20,
                              8,
                              20,
                              MediaQuery.paddingOf(context).bottom + 22,
                            ),
                            children: [
                              if (newest != null && featured != null) ...[
                                PostcardThreadCard(
                                  key: ValueKey('new-${newest.id}'),
                                  thread: featured,
                                  unread: newest,
                                  title: matches?[featured.matchId]?.aiTitle,
                                  onTap: () => onOpenUnread(newest!.id),
                                ),
                              ] else if (data != null &&
                                  !(threads.isEmpty && data.hasMore))
                                // 새 엽서가 없어도 맨 위 자리는 비워 두지 않는다.
                                PostcardQuietCard(
                                  thread: recent,
                                  empty: threads.isEmpty,
                                  replyCount: reply.length,
                                  onOpen: onOpen,
                                  onBrowseMoments: onBrowseMoments,
                                ),
                              if (reply.isNotEmpty) ...[
                                section(
                                  l10n.postcardArchiveSectionReply(
                                    reply.length,
                                  ),
                                ),
                                ...reply.map(row),
                              ],
                              if (waiting.isNotEmpty) ...[
                                section(
                                  l10n.postcardArchiveSectionWaiting(
                                    waiting.length,
                                  ),
                                ),
                                ...waiting.map(row),
                              ],
                              if (data == null)
                                TextButton(
                                  onPressed: () =>
                                      ref.invalidate(postcardArchiveProvider),
                                  child: Text(l10n.commonRetry),
                                )
                              else if (data.hasMore)
                                TextButton(
                                  onPressed: data.loadingMore
                                      ? null
                                      : () => ref
                                            .read(
                                              postcardArchiveProvider.notifier,
                                            )
                                            .loadMore(),
                                  child: Text(
                                    data.loadingMore
                                        ? l10n.postcardLoadingMore
                                        : data.hasError
                                        ? l10n.postcardRetryFailedLoad
                                        : l10n.postcardLoadEarlier,
                                  ),
                                ),
                            ],
                          ),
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
