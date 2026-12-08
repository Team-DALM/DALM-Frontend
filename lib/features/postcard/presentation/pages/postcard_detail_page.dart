import 'package:dalm/features/safety/domain/entities/report.dart';
import 'package:dalm/features/safety/presentation/routes/safety_routes.dart';

import '../../domain/postcard_repository.dart';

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
import '../postcard_providers.dart';
import '../widgets/postcard_envelope.dart';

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
  String? _openPostcardId;

  @override
  void initState() {
    super.initState();
    _openPostcardId = widget.postcardId;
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

    final openId = _openPostcardId;
    if (openId != null &&
        !_requestedReads.contains(openId) &&
        thread?.unreadIds.contains(openId) == true) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _openPostcardId == openId) _markRead({openId});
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
                                itemBuilder: (context, index) {
                                  final message = thread.messages[index];
                                  final id = message.postcard.id;
                                  final expanded = _openPostcardId == id;
                                  final envelope = PostcardEnvelope(
                                    key: ValueKey(id),
                                    message: message,
                                    expanded: expanded,
                                    hasPrevious: index > 0,
                                    hasNext: index < thread.messages.length - 1,
                                    onTap: () => setState(() {
                                      _openPostcardId = expanded ? null : id;
                                    }),
                                  );
                                  if (message.folder != PostcardFolder.received)
                                    return envelope;
                                  return Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      envelope,
                                      if (expanded)
                                        TextButton(
                                          onPressed: () => openSafetyReport(
                                            context,
                                            ref,
                                            targetType:
                                                ReportTargetType.postcard,
                                            targetId: id,
                                            preview: message.postcard.content,
                                          ),
                                          child: const Text('이 엽서 신고'),
                                        ),
                                    ],
                                  );
                                },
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
