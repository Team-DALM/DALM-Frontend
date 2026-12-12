import 'package:dalm/core/widgets/dalm_loading_skeleton.dart';
import 'package:dalm/features/safety/domain/entities/report.dart';
import 'package:dalm/features/safety/presentation/routes/safety_routes.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../../../core/widgets/dalm_app_bar.dart';
import '../../../../core/widgets/dalm_button.dart';
import '../../../../core/widgets/dalm_photo_pair.dart';
import '../../../match/domain/entities/match_detail.dart';
import '../../../match/presentation/view_models/match_detail_view_model.dart';
import '../../domain/postcard_repository.dart';
import '../postcard_providers.dart';
import '../widgets/postcard_envelope.dart';

class PostcardDetailPage extends ConsumerStatefulWidget {
  const PostcardDetailPage({
    super.key,
    this.matchId,
    this.postcardId,
    this.openOnEntry = true,
    required this.onWrite,
    required this.onOpenMatch,
  }) : assert(matchId != null || postcardId != null);

  final String? matchId;
  final String? postcardId;
  final bool openOnEntry;
  final Future<void> Function(String matchId) onWrite;
  final ValueChanged<String> onOpenMatch;

  @override
  ConsumerState<PostcardDetailPage> createState() => _PostcardDetailPageState();
}

class _PostcardDetailPageState extends ConsumerState<PostcardDetailPage> {
  final _requestedReads = <String>{};
  Set<String> _failedReads = {};
  bool _openingComposer = false;
  String? _openPostcardId;
  final _notificationAnchor = GlobalKey();
  bool _positionedNotification = false;

  @override
  void initState() {
    super.initState();
    if (widget.openOnEntry) _openPostcardId = widget.postcardId;
  }

  void _showNotificationTarget() {
    if (_positionedNotification) return;
    final targetContext = _notificationAnchor.currentContext;
    if (targetContext == null) return;
    _positionedNotification = true;
    Scrollable.ensureVisible(targetContext, alignment: 0.15);
    if (mounted) setState(() {});
  }

  PostcardThread? _findThread(List<PostcardThread> threads) =>
      threads.where((thread) {
        final matchId = widget.matchId;
        if (matchId != null) return thread.matchId == matchId;
        return thread.messages.any(
          (message) => message.postcard.id == widget.postcardId,
        );
      }).firstOrNull;

  Future<void> _markRead(
    Iterable<String> ids,
    PostcardArchiveController controller,
  ) async {
    final pending = ids.toSet().difference(_requestedReads);
    if (pending.isEmpty) return;
    _requestedReads.addAll(pending);
    final failed = await controller.markRead(pending);
    if (mounted && (failed.isNotEmpty || _failedReads.isNotEmpty)) {
      setState(
        () => _failedReads = _failedReads.difference(pending)..addAll(failed),
      );
    }
  }

  void _retryFailedReads(PostcardArchiveController controller) {
    final failed = _failedReads;
    if (failed.isEmpty) return;

    setState(() => _failedReads = {});
    _requestedReads.removeAll(failed);
    _markRead(failed, controller);
  }

  Future<void> _refresh(
    String? matchId,
    AsyncNotifierProvider<PostcardArchiveController, PostcardArchive> provider,
  ) async {
    if (matchId != null) ref.invalidate(matchDetailViewModelProvider(matchId));
    try {
      ref.invalidate(provider);
      await ref.read(provider.future);
    } catch (_) {
      // The archive state displays the error and retry action.
    }
  }

  Future<void> _write(String matchId) async {
    if (_openingComposer) return;
    setState(() => _openingComposer = true);
    try {
      await widget.onWrite(matchId);
    } finally {
      if (mounted) setState(() => _openingComposer = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final postcardId = widget.postcardId;
    final target = postcardId == null
        ? null
        : ref.watch(postcardTargetProvider(postcardId));
    final postcard = target?.value;
    final scope = widget.matchId ?? postcard?.matchId;
    final provider = scope == null
        ? postcardArchiveProvider
        : postcardConversationProvider(scope);
    final archive = ref.watch(provider);
    final threads = archive.value?.threads ?? const <PostcardThread>[];
    final loadedThread = _findThread(threads);
    final matchThread = postcard?.matchId == null
        ? null
        : threads
              .where((item) => item.matchId == postcard!.matchId)
              .firstOrNull;
    final thread =
        loadedThread ??
        (postcard == null
            ? null
            : PostcardThread(
                matchId: postcard.matchId,
                messages: [
                  ...?matchThread?.messages,
                  (postcard: postcard, folder: PostcardFolder.received),
                ]..sort(compareMessages),
              ));
    final messages = thread?.messages.reversed.toList() ?? <PostcardMessage>[];
    if (postcardId != null) {
      final targetIndex = messages.indexWhere(
        (item) => item.postcard.id == postcardId,
      );
      if (targetIndex >= 0) {
        messages.insert(0, messages.removeAt(targetIndex));
        if (!_positionedNotification) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _showNotificationTarget();
          });
        }
      }
    }
    final matchId = thread?.matchId ?? widget.matchId;
    final matchState = matchId == null
        ? null
        : ref.watch(matchDetailViewModelProvider(matchId));
    final match = matchState?.value;
    final canReply =
        matchState?.isLoading == false &&
        match?.postcardPermission == PostcardPermission.canSend;

    final openId = _openPostcardId;
    if (openId != null &&
        (postcardId != openId || _positionedNotification) &&
        !_requestedReads.contains(openId) &&
        thread?.unreadIds.contains(openId) == true) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _openPostcardId == openId) {
          _markRead({openId}, ref.read(provider.notifier));
        }
      });
    }

    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: const DalmAppBar(title: '주고받은 엽서', showBackButton: true),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: archive.when(
                loading: () =>
                    const DalmLoadingSkeleton(DalmLoadingLayout.postcardThread),
                error: (_, _) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('엽서를 불러오지 못했어요.'),
                      TextButton(
                        onPressed: () => _refresh(matchId, provider),
                        child: const Text('다시 시도'),
                      ),
                    ],
                  ),
                ),
                data: (data) => thread == null
                    ? Center(
                        child: target?.isLoading == true
                            ? const DalmLoadingSkeleton(
                                DalmLoadingLayout.postcardThread,
                              )
                            : postcardId == null
                            ? data.hasMore
                                  ? TextButton(
                                      onPressed: data.loadingMore
                                          ? null
                                          : () => ref
                                                .read(provider.notifier)
                                                .loadMore(),
                                      child: const Text('이전 엽서 더 보기'),
                                    )
                                  : const Text('엽서를 찾지 못했어요.')
                            : TextButton(
                                onPressed: () => ref.invalidate(
                                  postcardTargetProvider(postcardId),
                                ),
                                child: const Text('엽서를 불러오지 못했어요. 다시 시도'),
                              ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => _refresh(matchId, provider),
                        child: CustomScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          slivers: [
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(
                                20,
                                24,
                                20,
                                18,
                              ),
                              sliver: SliverToBoxAdapter(
                                child: _ThreadHeader(
                                  thread: thread,
                                  match: match,
                                  onOpenMatch: match == null
                                      ? null
                                      : () => widget.onOpenMatch(match.matchId),
                                ),
                              ),
                            ),
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  0,
                                  32,
                                  10,
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.arrow_downward_rounded,
                                      size: 14,
                                      color: DalmColors.secondaryAction,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      postcardId == null
                                          ? '최근 엽서부터'
                                          : '선택한 엽서 · 아래는 최신순',
                                      style: DalmTypography.caption.copyWith(
                                        color: DalmColors.secondaryAction,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SliverPadding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              sliver: SliverList.builder(
                                itemCount: messages.length,
                                itemBuilder: (context, index) {
                                  final message = messages[index];
                                  final id = message.postcard.id;
                                  final expanded = _openPostcardId == id;
                                  final envelope = PostcardEnvelope(
                                    key: ValueKey(id),
                                    message: message,
                                    expanded: expanded,
                                    hasPrevious: index > 0,
                                    hasNext: index < messages.length - 1,
                                    onTap: () => setState(() {
                                      _openPostcardId = expanded ? null : id;
                                    }),
                                  );
                                  final entry =
                                      message.folder != PostcardFolder.received
                                      ? envelope
                                      : Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            envelope,
                                            if (expanded)
                                              TextButton(
                                                onPressed: () =>
                                                    openSafetyReport(
                                                      context,
                                                      ref,
                                                      targetType:
                                                          ReportTargetType
                                                              .postcard,
                                                      targetId: id,
                                                      preview: message
                                                          .postcard
                                                          .content,
                                                    ),
                                                child: const Text('이 엽서 신고'),
                                              ),
                                          ],
                                        );
                                  return id == postcardId
                                      ? KeyedSubtree(
                                          key: _notificationAnchor,
                                          child: entry,
                                        )
                                      : entry;
                                },
                              ),
                            ),
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                              sliver: SliverToBoxAdapter(
                                child: Column(
                                  children: [
                                    if (data.hasMore)
                                      TextButton(
                                        onPressed: data.loadingMore
                                            ? null
                                            : () => ref
                                                  .read(provider.notifier)
                                                  .loadMore(),
                                        child: Text(
                                          data.loadingMore
                                              ? '엽서를 불러오는 중…'
                                              : data.hasError
                                              ? '불러오지 못한 엽서 다시 시도'
                                              : '이전 엽서 더 보기',
                                        ),
                                      ),
                                    if (_failedReads.isNotEmpty)
                                      TextButton(
                                        onPressed: () => _retryFailedReads(
                                          ref.read(provider.notifier),
                                        ),
                                        child: const Text('읽음 처리 다시 시도'),
                                      ),
                                    if (matchState?.hasError == true)
                                      TextButton(
                                        onPressed: () => ref.invalidate(
                                          matchDetailViewModelProvider(
                                            matchId!,
                                          ),
                                        ),
                                        child: const Text('답장 가능 여부 다시 확인'),
                                      ),
                                    if (match?.postcardPermission
                                        case PostcardPermission
                                                .waitingForFirst ||
                                            PostcardPermission.waitingForReply)
                                      Text(
                                        '상대의 엽서를 기다리고 있어요.',
                                        style: DalmTypography.caption.copyWith(
                                          color: DalmColors.textSecondary,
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
            ),
            if (thread != null && matchId != null && canReply)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: DalmButton(
                  label: '답장 쓰기',
                  onPressed: _openingComposer ? null : () => _write(matchId),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ThreadHeader extends StatelessWidget {
  const _ThreadHeader({
    required this.thread,
    required this.match,
    this.onOpenMatch,
  });

  final PostcardThread thread;
  final MatchDetail? match;
  final VoidCallback? onOpenMatch;

  @override
  Widget build(BuildContext context) {
    final detail = match;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (detail != null &&
            !detail.myPhoto.deleted &&
            !detail.partnerPhoto.deleted) ...[
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: _ThreadPhotos(
                leftUrl: detail.myImageUrl,
                rightUrl: detail.partnerImageUrl,
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
        Row(
          children: [
            Expanded(
              child: Text(
                '${thread.partnerName} 님과',
                style: DalmTypography.bodyBold,
              ),
            ),
            if (onOpenMatch != null)
              TextButton(onPressed: onOpenMatch, child: const Text('순간 보기')),
          ],
        ),
        const SizedBox(height: 8),
        const Divider(height: 1, color: DalmColors.border),
      ],
    );
  }
}

class _ThreadPhotos extends StatefulWidget {
  const _ThreadPhotos({required this.leftUrl, required this.rightUrl});

  final String leftUrl;
  final String rightUrl;

  @override
  State<_ThreadPhotos> createState() => _ThreadPhotosState();
}

class _ThreadPhotosState extends State<_ThreadPhotos> {
  late var _left = AuthenticatedNetworkImageProvider(widget.leftUrl);
  late var _right = AuthenticatedNetworkImageProvider(widget.rightUrl);

  @override
  void didUpdateWidget(covariant _ThreadPhotos oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.leftUrl != oldWidget.leftUrl) {
      _left = AuthenticatedNetworkImageProvider(widget.leftUrl);
    }
    if (widget.rightUrl != oldWidget.rightUrl) {
      _right = AuthenticatedNetworkImageProvider(widget.rightUrl);
    }
  }

  @override
  Widget build(BuildContext context) => DalmPhotoPair(
    leftImage: _left,
    rightImage: _right,
    status: DalmPhotoPairStatus.revealed,
  );
}
