import 'dart:math' as math;

import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/error/network_exception.dart';
import '../../../../core/widgets/dalm_app_bar.dart';
import '../../../../core/widgets/dalm_button.dart';
import '../../../../core/widgets/dalm_refresh.dart';
import '../../../match/domain/entities/match_detail.dart';
import '../../../match/presentation/view_models/match_detail_view_model.dart';
import '../../domain/postcard_repository.dart';
import '../postcard_providers.dart';
import '../view_models/postcard_write_view_model.dart';
import '../widgets/postcard_management.dart';
import '../widgets/postcard_message_entry.dart';
import '../widgets/postcard_stage.dart';
import '../widgets/postcard_translation_checks.dart';

/// 한 사람과 주고받은 엽서를 최신순으로 모두 보는 화면.
///
/// 읽은 엽서와 보낸 엽서는 펼친 편지지로, 아직 열지 않은 엽서는 봉한 봉투로 놓는다.
class PostcardDetailPage extends ConsumerStatefulWidget {
  const PostcardDetailPage({
    super.key,
    this.matchId,
    this.postcardId,
    required this.onOpenPostcard,
    required this.onWrite,
    required this.onOpenMatch,
    required this.onBlocked,
  }) : assert(matchId != null || postcardId != null);

  final String? matchId;

  /// 매칭을 알 수 없는 옛 엽서를 볼 때만 쓴다.
  final String? postcardId;

  /// 봉한 봉투를 눌렀을 때.
  final ValueChanged<String> onOpenPostcard;
  final Future<void> Function(String matchId) onWrite;
  final ValueChanged<String> onOpenMatch;

  /// 상대를 차단해 이 대화를 더 볼 수 없을 때.
  final VoidCallback onBlocked;

  @override
  ConsumerState<PostcardDetailPage> createState() => _PostcardDetailPageState();
}

class _PostcardDetailPageState extends ConsumerState<PostcardDetailPage> {
  bool _openingComposer = false;

  /// 답장을 보낼 때 들고 있던 매칭. 아직 내 차례라고 적혀 있다.
  MatchDetail? _matchBeforeReply;
  late final _translation = PostcardTranslationChecks(
    check: (id) => ref.read(_provider.notifier).refreshPostcards({id}),
    onChecked: () => setState(() {}),
  );

  AsyncNotifierProvider<PostcardArchiveController, PostcardArchive>
  get _provider {
    final matchId = widget.matchId;
    return matchId == null
        ? postcardArchiveProvider
        : postcardConversationProvider(matchId);
  }

  @override
  void dispose() {
    _translation.dispose();
    super.dispose();
  }

  PostcardThread? _findThread(List<PostcardThread> threads) =>
      threads.where((thread) {
        final matchId = widget.matchId;
        if (matchId != null) return thread.matchId == matchId;
        return thread.messages.any(
          (message) => message.postcard.id == widget.postcardId,
        );
      }).firstOrNull;

  Future<void> _refresh(String? matchId) async {
    if (matchId != null) ref.invalidate(matchDetailViewModelProvider(matchId));
    _translation.restart();
    try {
      ref.invalidate(_provider);
      await ref.read(_provider.future);
    } catch (_) {
      // The archive state displays the error and retry action.
    }
  }

  Future<void> _write(String matchId) async {
    if (_openingComposer) return;
    setState(() => _openingComposer = true);
    final watching = ref.listenManual(postcardWriteViewModelProvider(matchId), (
      _,
      next,
    ) {
      if (next.value?.sentPostcard == null) return;
      _matchBeforeReply = ref.read(matchDetailViewModelProvider(matchId)).value;
    });
    try {
      await widget.onWrite(matchId);
    } finally {
      watching.close();
      if (mounted) setState(() => _openingComposer = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final archive = ref.watch(_provider);
    final data = archive.value;
    var thread = _findThread(data?.threads ?? const []);
    // 목록에 아직 없는 엽서는 한 장만 따로 받아 보여 준다.
    final postcardId = widget.postcardId;
    final target = thread == null && postcardId != null
        ? ref.watch(postcardTargetProvider(postcardId))
        : null;
    if (target?.value case final postcard?) {
      thread = PostcardThread(
        matchId: postcard.matchId,
        messages: [(postcard: postcard, folder: PostcardFolder.received)],
      );
    }
    final matchId = thread?.matchId ?? widget.matchId;
    final matchState = matchId == null
        ? null
        : ref.watch(matchDetailViewModelProvider(matchId));
    final match = matchState?.value;

    final waiting = thread?.pendingTranslationIds.toList() ?? const [];
    if (waiting.isNotEmpty) _translation.schedule(waiting);

    return PostcardStage(
      appBar: DalmAppBar(
        title: context.l10n.postcardDetailTitle,
        showBackButton: true,
        onDark: true,
      ),
      photoUrls: postcardStagePhotos(
        match,
        isLoading: matchState?.isLoading == true,
        fallbackUrl: thread?.latest.postcard.thumbnailUrl,
      ),
      // 배경 위에 떠 있는 앱 바의 높이도 안전 영역에 들어 있다.
      child: SafeArea(
        child: thread == null
            ? _unavailable(context, archive, target)
            : LayoutBuilder(
                builder: (context, constraints) => _conversation(
                  context,
                  thread!,
                  data,
                  match,
                  matchState,
                  // 태블릿에서도 편지지 폭을 지킨다.
                  side: math.max(20, (constraints.maxWidth - 480) / 2),
                ),
              ),
      ),
    );
  }

  Widget _unavailable(
    BuildContext context,
    AsyncValue<PostcardArchive> archive,
    AsyncValue<Postcard>? target,
  ) {
    final l10n = context.l10n;
    final data = archive.value;
    if (archive.isLoading && data == null || target?.isLoading == true) {
      return const PostcardStageLoading();
    }
    final targetError = target?.error;
    // 지워졌거나 볼 수 없는 엽서는 다시 받아도 같으므로 재시도를 권하지 않는다.
    if (targetError case NetworkException(statusCode: 404)) {
      return PostcardStageFailure(message: l10n.postcardDetailNotFound);
    }
    if (targetError != null) {
      return PostcardStageFailure(
        message: l10n.postcardDetailLoadFailed,
        onRetry: () =>
            ref.invalidate(postcardTargetProvider(widget.postcardId!)),
      );
    }
    if (data == null) {
      return PostcardStageFailure(
        message: l10n.postcardDetailLoadFailed,
        onRetry: () => _refresh(widget.matchId),
      );
    }
    return data.hasMore
        ? Center(child: _loadMore(context, data))
        : PostcardStageFailure(message: l10n.postcardDetailNotFound);
  }

  Widget _loadMore(BuildContext context, PostcardArchive data) {
    final l10n = context.l10n;
    return PostcardStageAction(
      label: data.loadingMore
          ? l10n.postcardLoadingMore
          : data.hasError
          ? l10n.postcardRetryFailedLoad
          : l10n.postcardLoadEarlier,
      onPressed: data.loadingMore
          ? null
          : () => ref.read(_provider.notifier).loadMore(),
    );
  }

  Widget _conversation(
    BuildContext context,
    PostcardThread thread,
    PostcardArchive? data,
    MatchDetail? match,
    AsyncValue<MatchDetail?>? matchState, {
    required double side,
  }) {
    final l10n = context.l10n;
    final matchId = thread.matchId;
    final messages = thread.messages.reversed.toList();
    final permission = match?.postcardPermission;
    // 열지 않은 엽서가 있으면 먼저 읽고, 펼친 편지에서 답장한다. 매칭을 다시 받는
    // 동안에도 버튼을 두되, 방금 답장했다면 새로 받을 때까지 내 차례로 보지 않는다.
    final canReply =
        matchId != null &&
        permission == PostcardPermission.canSend &&
        !identical(match, _matchBeforeReply) &&
        thread.unreadIds.isEmpty;
    return Column(
      children: [
        Expanded(
          child: DalmRefresh(
            color: DalmColors.textInverse,
            onRefresh: () => _refresh(matchId),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(side, 4, side, 8),
                  sliver: SliverToBoxAdapter(
                    child: _ThreadHeader(
                      name: thread.partnerName,
                      onOpenMatch: match == null
                          ? null
                          : () => widget.onOpenMatch(match.matchId),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: side),
                  sliver: SliverList.builder(
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[index];
                      final postcard = message.postcard;
                      return Padding(
                        key: ValueKey(postcard.id),
                        padding: const EdgeInsets.only(bottom: 26),
                        child: message.isSealed
                            ? SealedPostcardEntry(
                                postcard: postcard,
                                onTap: () => widget.onOpenPostcard(postcard.id),
                              )
                            : PostcardSheet(
                                message: message,
                                // 새 엽서가 위에 놓여도 기울기가 바뀌지 않게 아래부터 센다.
                                turn: (messages.length - index).isEven
                                    ? -.4
                                    : .5,
                                onManage:
                                    message.folder == PostcardFolder.received
                                    ? () => openPostcardManagement(
                                        context,
                                        ref,
                                        postcard: postcard,
                                        partnerId: match?.partner?.id,
                                        onBlocked: widget.onBlocked,
                                      )
                                    : null,
                              ),
                      );
                    },
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(side, 0, side, 24),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      children: [
                        if (data != null && data.hasMore)
                          _loadMore(context, data),
                        if (matchState?.hasError == true)
                          PostcardStageAction(
                            label: l10n.postcardDetailRecheckReply,
                            onPressed: () => ref.invalidate(
                              matchDetailViewModelProvider(matchId!),
                            ),
                          ),
                        if (permission
                            case PostcardPermission.waitingForFirst ||
                                PostcardPermission.waitingForReply)
                          Text(
                            l10n.postcardDetailWaiting,
                            textAlign: TextAlign.center,
                            style: postcardStageCaption,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (canReply)
          Padding(
            padding: EdgeInsets.fromLTRB(side, 8, side, 12),
            child: DalmButton(
              label: l10n.postcardDetailWriteReply,
              variant: DalmButtonVariant.light,
              onPressed: _openingComposer ? null : () => _write(matchId),
            ),
          ),
      ],
    );
  }
}

class _ThreadHeader extends StatelessWidget {
  const _ThreadHeader({required this.name, this.onOpenMatch});

  final String name;
  final VoidCallback? onOpenMatch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SizedBox(
      width: double.infinity,
      // 이름이 길거나 글씨를 키우면 오른쪽 행동을 다음 줄로 내린다.
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          Text(
            l10n.postcardThreadPartnerName(name),
            style: DalmTypography.serifDisplay.copyWith(
              fontSize: 25,
              color: DalmColors.textInverse,
            ),
          ),
          if (onOpenMatch != null)
            PostcardStageAction(
              label: l10n.postcardDetailViewMoment,
              onPressed: onOpenMatch,
            ),
        ],
      ),
    );
  }
}
