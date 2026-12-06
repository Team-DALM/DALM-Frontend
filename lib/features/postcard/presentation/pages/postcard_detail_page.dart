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

class PostcardDetailPage extends ConsumerStatefulWidget {
  const PostcardDetailPage({
    super.key,
    this.matchId,
    this.postcardId,
    required this.onWrite,
    required this.onOpenMatch,
  }) : assert(matchId != null || postcardId != null);

  final String? matchId;
  final String? postcardId;
  final Future<void> Function(String matchId) onWrite;
  final ValueChanged<String> onOpenMatch;

  @override
  ConsumerState<PostcardDetailPage> createState() => _PostcardDetailPageState();
}

class _PostcardDetailPageState extends ConsumerState<PostcardDetailPage> {
  final _requestedReads = <String>{};
  Set<String> _failedReads = {};
  bool _openingComposer = false;

  @override
  void initState() {
    super.initState();
    if (widget.postcardId == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cached = ref.read(postcardArchiveProvider).asData?.value;
      if (cached != null && _findThread(cached) == null) {
        ref.invalidate(postcardArchiveProvider);
      }
    });
  }

  PostcardThread? _findThread(List<PostcardThread> threads) =>
      threads.where((thread) {
        final matchId = widget.matchId;
        if (matchId != null) return thread.matchId == matchId;
        return thread.messages.any(
          (message) => message.postcard.id == widget.postcardId,
        );
      }).firstOrNull;

  Future<void> _markRead(Set<String> ids) async {
    final pending = ids.difference(_requestedReads);
    if (pending.isEmpty) return;
    _requestedReads.addAll(pending);
    final failed = await ref
        .read(postcardArchiveProvider.notifier)
        .markRead(pending);
    if (mounted && (failed.isNotEmpty || _failedReads.isNotEmpty)) {
      setState(
        () => _failedReads = _failedReads.difference(pending)..addAll(failed),
      );
    }
  }

  Future<void> _refresh(String? matchId) async {
    if (matchId != null) ref.invalidate(matchDetailViewModelProvider(matchId));
    try {
      ref.invalidate(postcardArchiveProvider);
      await ref.read(postcardArchiveProvider.future);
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
    final archive = ref.watch(postcardArchiveProvider);
    final thread = _findThread(archive.value ?? const []);
    final matchId = thread?.matchId ?? widget.matchId;
    final matchState = matchId == null
        ? null
        : ref.watch(matchDetailViewModelProvider(matchId));
    final match = matchState?.asData?.value;
    final canReply =
        matchState?.isLoading == false &&
        match?.postcardPermission == PostcardPermission.canSend;

    if (thread != null) {
      final unread = thread.unreadIds.toSet().difference(_requestedReads);
      if (unread.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _markRead(unread);
        });
      }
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
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('엽서를 불러오지 못했어요.'),
                      TextButton(
                        onPressed: () => _refresh(matchId),
                        child: const Text('다시 시도'),
                      ),
                    ],
                  ),
                ),
                data: (_) => thread == null
                    ? const Center(child: Text('엽서를 찾지 못했어요.'))
                    : RefreshIndicator(
                        onRefresh: () => _refresh(matchId),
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
                            SliverPadding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              sliver: SliverList.builder(
                                itemCount: thread.messages.length,
                                itemBuilder: (context, index) =>
                                    _PostcardMessageCard(
                                      message: thread.messages[index],
                                    ),
                              ),
                            ),
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                              sliver: SliverToBoxAdapter(
                                child: Column(
                                  children: [
                                    if (_failedReads.isNotEmpty)
                                      TextButton(
                                        onPressed: () {
                                          final failed = _failedReads;
                                          _requestedReads.removeAll(failed);
                                          _markRead(failed);
                                        },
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
              child: DalmPhotoPair(
                leftImage: AuthenticatedNetworkImageProvider(detail.myImageUrl),
                rightImage: AuthenticatedNetworkImageProvider(
                  detail.partnerImageUrl,
                ),
                status: DalmPhotoPairStatus.revealed,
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

class _PostcardMessageCard extends StatelessWidget {
  const _PostcardMessageCard({required this.message});

  final PostcardMessage message;

  @override
  Widget build(BuildContext context) {
    final postcard = message.postcard;
    final received = message.folder == PostcardFolder.received;
    final when = postcard.sentAt.toLocal();
    final dates = MaterialLocalizations.of(context);
    final date = dates.formatMediumDate(when);
    final time = dates.formatTimeOfDay(
      TimeOfDay.fromDateTime(when),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    return Padding(
      padding: EdgeInsets.only(
        bottom: 12,
        left: received ? 0 : 24,
        right: received ? 24 : 0,
      ),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: received ? DalmColors.surface : DalmColors.surfaceMuted,
          border: Border.all(color: DalmColors.border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  received ? '받은 엽서' : '보낸 엽서',
                  style: DalmTypography.caption.copyWith(
                    color: DalmColors.secondaryAction,
                  ),
                ),
                Text(
                  '$date · $time',
                  style: DalmTypography.caption.copyWith(
                    color: DalmColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SelectableText(postcard.content, style: DalmTypography.serifBody),
          ],
        ),
      ),
    );
  }
}
