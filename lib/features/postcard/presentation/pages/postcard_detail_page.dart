import 'dart:async';

import 'package:dalm/core/widgets/dalm_refresh.dart';
import 'package:dalm/core/widgets/dalm_loading_skeleton.dart';
import 'package:dalm/features/safety/domain/entities/report.dart';
import 'package:dalm/features/safety/presentation/routes/safety_routes.dart';
import 'package:dalm/l10n/l10n.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../../../core/widgets/dalm_app_bar.dart';
import '../../../../core/widgets/dalm_button.dart';
import '../../../../core/widgets/dalm_dialog.dart';
import '../../../../core/widgets/dalm_photo_pair.dart';
import '../../../../core/widgets/dalm_sheet.dart';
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

  // 번역을 기다리는 엽서를 다시 확인하는 간격. 다 쓰면(약 50초) 더 묻지 않고,
  // 새로고침하거나 다시 들어오면 그때의 상태를 보여 준다.
  static const _translationChecks = [2, 3, 5, 8, 13, 20];
  final _translationTimers = <String, Timer>{};
  final _translationAttempts = <String, int>{};

  @override
  void initState() {
    super.initState();
    if (widget.openOnEntry) _openPostcardId = widget.postcardId;
  }

  @override
  void dispose() {
    for (final timer in _translationTimers.values) {
      timer.cancel();
    }
    super.dispose();
  }

  void _scheduleTranslationChecks(
    Iterable<String> ids,
    AsyncNotifierProvider<PostcardArchiveController, PostcardArchive> provider,
  ) {
    for (final id in ids) {
      final attempt = _translationAttempts[id] ?? 0;
      if (_translationTimers.containsKey(id) ||
          attempt >= _translationChecks.length) {
        continue;
      }
      _translationTimers[id] = Timer(
        Duration(seconds: _translationChecks[attempt]),
        () async {
          _translationAttempts[id] = attempt + 1;
          await ref.read(provider.notifier).refreshPostcards({id});
          // 알림으로 열어 목록에 아직 없는 엽서는 단건 조회로 보여 준다.
          if (mounted && id == widget.postcardId) {
            ref.invalidate(postcardTargetProvider(id));
          }
          _translationTimers.remove(id);
          if (mounted) setState(() {});
        },
      );
    }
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
    // 새로고침하면 번역 확인도 처음부터 다시 한다.
    _translationAttempts.clear();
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

  Future<void> _showManagement(PostcardMessage message) async {
    final l10n = context.l10n;
    final report = await showDalmSheet<bool>(
      context,
      builder: (sheetContext) => DalmSheetFrame(
        title: l10n.postcardDetailManageTitle,
        children: [
          const SizedBox(height: 14),
          const Divider(height: 1, color: DalmColors.border),
          DalmSheetRow(
            title: l10n.postcardDetailReport,
            description: l10n.postcardDetailReportDescription,
            titleColor: DalmColors.destructive,
            onTap: () => Navigator.of(sheetContext).pop(true),
          ),
          const SizedBox(height: 20),
          DalmDialogButton(
            label: l10n.commonCancel,
            variant: DalmDialogButtonVariant.secondary,
            onPressed: () => Navigator.of(sheetContext).pop(),
          ),
        ],
      ),
    );
    if (report != true || !mounted) return;
    await openSafetyReport(
      context,
      ref,
      targetType: ReportTargetType.postcard,
      targetId: message.postcard.id,
      preview: message.postcard.content,
    );
  }

  Widget _envelope(PostcardMessage message, String? postcardId) {
    final id = message.postcard.id;
    final expanded = _openPostcardId == id;
    final entry = PostcardEnvelope(
      key: ValueKey(id),
      message: message,
      expanded: expanded,
      onTap: () => setState(() {
        _openPostcardId = expanded ? null : id;
      }),
    );
    return id == postcardId
        ? KeyedSubtree(key: _notificationAnchor, child: entry)
        : entry;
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
    // 알림으로 들어와도 순서는 바꾸지 않는다. 모든 엽서는 보낸 시각 기준 최신순이고,
    // 알림 대상은 제자리에서 펼친 뒤 그 위치로 스크롤한다.
    final messages = thread?.messages.reversed.toList() ?? <PostcardMessage>[];
    if (postcardId != null) {
      final hasTarget = messages.any((item) => item.postcard.id == postcardId);
      if (hasTarget) {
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

    final pendingTranslations = thread?.pendingTranslationIds.toList() ?? [];
    if (pendingTranslations.any((id) => !_translationTimers.containsKey(id))) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scheduleTranslationChecks(pendingTranslations, provider);
      });
    }

    // 신고는 지금 펼친 받은 엽서에만 할 수 있다.
    final reportable = messages
        .where(
          (item) =>
              item.postcard.id == openId &&
              item.folder == PostcardFolder.received,
        )
        .firstOrNull;

    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: l10n.postcardDetailTitle,
        showBackButton: true,
        onMorePressed: reportable == null
            ? null
            : () => _showManagement(reportable),
      ),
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
                      Text(l10n.postcardDetailLoadFailed),
                      TextButton(
                        onPressed: () => _refresh(matchId, provider),
                        child: Text(l10n.commonRetry),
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
                                      child: Text(l10n.postcardLoadEarlier),
                                    )
                                  : Text(l10n.postcardDetailNotFound)
                            : TextButton(
                                onPressed: () => ref.invalidate(
                                  postcardTargetProvider(postcardId),
                                ),
                                child: Text(l10n.postcardDetailLoadFailedRetry),
                              ),
                      )
                    : DalmRefresh(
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
                                child: Text(
                                  l10n.postcardDetailNewestFirst,
                                  style: DalmTypography.caption.copyWith(
                                    color: DalmColors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                            SliverPadding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              // 화면 밖 줄을 만들지 않는 지연 목록이면 아래쪽 알림 대상이
                              // 아직 없어 GlobalKey가 비고 ensureVisible도 읽음 처리도
                              // 멈춘다. 한 대화의 엽서는 모두 만들어 두어 대상이 어디에
                              // 있든 실제 위젯에 앵커가 붙게 한다.
                              sliver: SliverToBoxAdapter(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    for (final message in messages)
                                      _envelope(message, postcardId),
                                  ],
                                ),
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
                                              ? l10n.postcardLoadingMore
                                              : data.hasError
                                              ? l10n.postcardRetryFailedLoad
                                              : l10n.postcardLoadEarlier,
                                        ),
                                      ),
                                    if (_failedReads.isNotEmpty)
                                      TextButton(
                                        onPressed: () => _retryFailedReads(
                                          ref.read(provider.notifier),
                                        ),
                                        child: Text(
                                          l10n.postcardDetailRetryMarkRead,
                                        ),
                                      ),
                                    if (matchState?.hasError == true)
                                      TextButton(
                                        onPressed: () => ref.invalidate(
                                          matchDetailViewModelProvider(
                                            matchId!,
                                          ),
                                        ),
                                        child: Text(
                                          l10n.postcardDetailRecheckReply,
                                        ),
                                      ),
                                    if (match?.postcardPermission
                                        case PostcardPermission
                                                .waitingForFirst ||
                                            PostcardPermission.waitingForReply)
                                      Text(
                                        l10n.postcardDetailWaiting,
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
                  label: l10n.postcardDetailWriteReply,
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
              child: Text(thread.partnerName, style: DalmTypography.title),
            ),
            if (onOpenMatch != null)
              TextButton(
                onPressed: onOpenMatch,
                style: TextButton.styleFrom(
                  foregroundColor: DalmColors.textWarm,
                ),
                child: Text(context.l10n.postcardDetailViewMoment),
              ),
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
  late var _left = AuthenticatedNetworkImageProvider(
    widget.leftUrl,
    size: DalmImageSize.medium,
  );
  late var _right = AuthenticatedNetworkImageProvider(
    widget.rightUrl,
    size: DalmImageSize.medium,
  );

  @override
  void didUpdateWidget(covariant _ThreadPhotos oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.leftUrl != oldWidget.leftUrl) {
      _left = AuthenticatedNetworkImageProvider(
        widget.leftUrl,
        size: DalmImageSize.medium,
      );
    }
    if (widget.rightUrl != oldWidget.rightUrl) {
      _right = AuthenticatedNetworkImageProvider(
        widget.rightUrl,
        size: DalmImageSize.medium,
      );
    }
  }

  @override
  Widget build(BuildContext context) => DalmPhotoPair(
    leftImage: _left,
    rightImage: _right,
    status: DalmPhotoPairStatus.revealed,
  );
}
