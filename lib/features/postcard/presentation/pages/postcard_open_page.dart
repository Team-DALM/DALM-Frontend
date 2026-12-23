import 'dart:async';
import 'dart:math' as math;

import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/accessibility/reduced_motion.dart';
import '../../../../core/error/network_exception.dart';
import '../../../../core/widgets/dalm_app_bar.dart';
import '../../../../core/widgets/dalm_button.dart';
import '../../../match/domain/entities/match_detail.dart';
import '../../../match/presentation/view_models/match_detail_view_model.dart';
import '../../domain/postcard_repository.dart';
import '../postcard_providers.dart';
import '../view_models/postcard_write_view_model.dart';
import '../widgets/postcard_letter.dart';
import '../widgets/postcard_management.dart';
import '../widgets/postcard_scene.dart';
import '../widgets/postcard_seal.dart';
import '../widgets/postcard_stage.dart';
import '../widgets/postcard_translation_checks.dart';

/// 받은 엽서 한 장을 여는 화면.
///
/// 아직 읽지 않았으면 왁스로 봉한 봉투부터 보여 주고, 봉인을 누르면 편지지가 올라와
/// 펼쳐진다. 이미 읽은 엽서는 펼친 채로 연다.
class PostcardOpenPage extends ConsumerStatefulWidget {
  const PostcardOpenPage({
    super.key,
    required this.postcardId,
    required this.onWrite,
    required this.onReplied,
    required this.onBlocked,
    this.onOpenThread,
  });

  final String postcardId;
  final Future<void> Function(String matchId) onWrite;

  /// 답장을 보내고 쓰기 화면에서 돌아왔을 때.
  final VoidCallback onReplied;

  /// 상대를 차단해 이 엽서를 더 볼 수 없을 때.
  final VoidCallback onBlocked;

  /// 주고받은 엽서를 모두 본다. 그 화면에서 왔으면 비운다.
  final ValueChanged<String>? onOpenThread;

  @override
  ConsumerState<PostcardOpenPage> createState() => _PostcardOpenPageState();
}

class _PostcardOpenPageState extends ConsumerState<PostcardOpenPage>
    with SingleTickerProviderStateMixin {
  static const _seal = PostcardSeal.basic;

  late final AnimationController _opening = AnimationController(
    vsync: this,
    duration: PostcardOpening.duration,
  )..addListener(_feelSealBreak);
  final _scroll = ScrollController();
  late final _translation = PostcardTranslationChecks(
    check: (_) => ref.read(_provider.notifier).recheck(),
    onChecked: () => setState(() {}),
  );

  /// 봉한 채로 보여 줄지 정했는지. 첫 엽서를 받았을 때 한 번만 정한다.
  bool _isPlaced = false;
  bool _feltSealBreak = false;
  bool _readFailed = false;
  bool _isWriting = false;
  bool _replied = false;

  /// 마지막으로 보여 준 엽서. 연결이 끊긴 채 다시 받아도 읽던 편지를 치우지 않는다.
  Postcard? _shown;

  AsyncNotifierProvider<PostcardTargetController, Postcard> get _provider =>
      postcardTargetProvider(widget.postcardId);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    PostcardScene.precache(context, _seal);
  }

  @override
  void dispose() {
    _translation.dispose();
    _scroll.dispose();
    _opening.dispose();
    super.dispose();
  }

  void _feelSealBreak() {
    final seconds =
        _opening.value * PostcardOpening.duration.inMilliseconds / 1000;
    if (_feltSealBreak || seconds < PostcardOpening.sealBreaksAt) return;
    _feltSealBreak = true;
    HapticFeedback.mediumImpact();
  }

  Future<void> _breakSeal() async {
    if (_opening.value > 0) return;
    // 봉한 봉투를 보는 동안 쓴 확인 횟수를 돌려놓는다.
    _translation.restart();
    unawaited(_markRead());
    if (prefersReducedMotion(context)) {
      _opening.value = 1;
    } else {
      // 화면을 나가면 멈춘다.
      await _opening.forward().orCancel.catchError((_) {});
    }
    // 다 펼치면 더보기와 답장 쓰기를 누를 수 있다.
    if (mounted) setState(() {});
  }

  Future<void> _markRead() async {
    final isRead = await ref.read(_provider.notifier).markRead();
    if (!mounted) return;
    if (_readFailed == isRead) setState(() => _readFailed = !isRead);
    _recheckTurn(unlessCanSend: true);
  }

  /// 누가 보낼 차례인지 다시 받는다. 엽서함이 상대의 답장 전에 받아 둔 매칭이 남아
  /// 있으면, 새 엽서를 열고도 답장할 수 없다고 나온다.
  void _recheckTurn({bool unlessCanSend = false}) {
    final matchId = _shown?.matchId;
    if (matchId == null) return;
    final provider = matchDetailViewModelProvider(matchId);
    if (!ref.exists(provider)) return;
    final match = ref.read(provider);
    if (match.isLoading) return;
    if (unlessCanSend &&
        !match.hasError &&
        match.value?.postcardPermission == PostcardPermission.canSend) {
      return;
    }
    ref.invalidate(provider);
  }

  Future<void> _write(String matchId) async {
    if (_isWriting) return;
    _isWriting = true;
    // 밀어서 돌아오면 쓰기 화면이 결과를 돌려주지 못하므로 보낸 상태를 직접 본다.
    final watching = ref.listenManual(postcardWriteViewModelProvider(matchId), (
      _,
      next,
    ) {
      if (next.value?.sentPostcard != null) setState(() => _replied = true);
    });
    try {
      await widget.onWrite(matchId);
    } finally {
      watching.close();
      _isWriting = false;
    }
    if (_replied && mounted) widget.onReplied();
  }

  /// 엽서함이 이미 받아 둔 엽서. 다시 받는 동안 봉투를 바로 보여 준다.
  Postcard? _fromArchive() {
    if (!ref.exists(postcardArchiveProvider)) return null;
    final threads = ref.read(postcardArchiveProvider).value?.threads;
    return threads
        ?.expand((thread) => thread.messages)
        .where((message) => message.postcard.id == widget.postcardId)
        .firstOrNull
        ?.postcard;
  }

  @override
  Widget build(BuildContext context) {
    final target = ref.watch(_provider);
    final postcard = _shown = target.value ?? _fromArchive() ?? _shown;
    if (postcard == null) {
      return PostcardStage(
        appBar: const DalmAppBar(title: '', showBackButton: true, onDark: true),
        child: _unavailable(context, target),
      );
    }

    if (!_isPlaced) {
      _isPlaced = true;
      if (postcard.isRead) {
        _feltSealBreak = true;
        _opening.value = 1;
      }
      final matchId = postcard.matchId;
      if (matchId != null &&
          ref.exists(matchDetailViewModelProvider(matchId))) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _recheckTurn();
        });
      }
    }
    if (postcard.translationStatus == PostcardTranslationStatus.pending) {
      _translation.schedule([postcard.id]);
    }

    final matchId = postcard.matchId;
    final matchState = matchId == null
        ? null
        : ref.watch(matchDetailViewModelProvider(matchId));
    final match = matchState?.value;
    final fallbackUrl = matchState?.isLoading == true
        ? null
        : postcard.thumbnailUrl;
    final openThread = widget.onOpenThread;
    return PostcardStage(
      appBar: DalmAppBar(
        title: '',
        showBackButton: true,
        onDark: true,
        onMorePressed: _opening.isCompleted && !_replied
            ? () => openPostcardManagement(
                context,
                ref,
                postcard: postcard,
                partnerId: match?.partner?.id,
                onBlocked: widget.onBlocked,
                onOpenThread: openThread == null || matchId == null
                    ? null
                    : () => openThread(matchId),
              )
            : null,
      ),
      photoUrls: postcardStagePhotos(
        match,
        isLoading: matchState?.isLoading == true,
        fallbackUrl: postcard.thumbnailUrl,
      ),
      // 답장을 보냈으면 이 화면도 함께 닫히므로, 읽던 편지가 스쳐 보이지 않게 비운다.
      child: _replied
          ? const SizedBox.shrink()
          : _scene(
              context,
              postcard: postcard,
              photos: PostcardLetterPhotos(
                match: match,
                fallbackUrl: fallbackUrl,
              ),
              action: _action(context, matchId, matchState),
            ),
    );
  }

  Widget _unavailable(BuildContext context, AsyncValue<Postcard> target) {
    if (target.isLoading) return const PostcardStageLoading();
    final l10n = context.l10n;
    // 지워졌거나 볼 수 없는 엽서는 다시 받아도 같으므로 재시도를 권하지 않는다.
    return switch (target.error) {
      NetworkException(statusCode: 404) => PostcardStageFailure(
        message: l10n.postcardDetailNotFound,
      ),
      _ => PostcardStageFailure(
        message: l10n.postcardDetailLoadFailed,
        onRetry: () => ref.invalidate(_provider),
      ),
    };
  }

  /// 봉투 아래쪽에 놓는 것. 내 차례면 답장 버튼, 기다리는 중이면 그 안내.
  Widget? _action(
    BuildContext context,
    String? matchId,
    AsyncValue<MatchDetail?>? matchState,
  ) {
    final l10n = context.l10n;
    final match = matchState?.value;
    Widget text(String value) => Text(
      value,
      textAlign: TextAlign.center,
      style: DalmTypography.body.copyWith(color: const Color(0xFF5F5A52)),
    );
    if (matchId != null &&
        matchState != null &&
        matchState.hasError &&
        !matchState.isLoading &&
        // 다시 받지 못했어도 내 차례인 것을 알고 있으면 답장 버튼을 그대로 둔다.
        match?.postcardPermission != PostcardPermission.canSend) {
      return Center(
        child: PaperTextAction(
          label: l10n.postcardDetailRecheckReply,
          onTap: () => ref.invalidate(matchDetailViewModelProvider(matchId)),
        ),
      );
    }
    return switch (match?.postcardPermission) {
      PostcardPermission.canSend => DalmButton(
        label: l10n.postcardDetailWriteReply,
        onPressed: () => _write(match!.matchId),
      ),
      // 다시 받는 동안에는 지난 상태일 수 있어 기다린다고 말하지 않는다.
      PostcardPermission.waitingForFirst ||
      PostcardPermission.waitingForReply when matchState!.isLoading => null,
      PostcardPermission.waitingForFirst ||
      PostcardPermission.waitingForReply => Center(
        heightFactor: 1,
        child: text(l10n.postcardDetailWaiting),
      ),
      PostcardPermission.blocked || null => null,
    };
  }

  Widget _scene(
    BuildContext context, {
    required Postcard postcard,
    required Widget photos,
    required Widget? action,
  }) {
    final l10n = context.l10n;
    final padding = MediaQuery.paddingOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = PostcardSceneLayout(
          size: constraints.biggest,
          padding: padding,
        );
        final height = layout.size.height;
        final crease = layout.letterTop + layout.photoHeight;
        final body = ConstrainedBox(
          // 짧은 편지도 봉투 속까지 이어지게 한다.
          constraints: BoxConstraints(minHeight: height - crease),
          child: Padding(
            // 긴 편지의 마지막 줄을 봉투 위까지 끌어 올릴 수 있게 한다.
            padding: EdgeInsets.fromLTRB(
              26,
              26,
              26,
              height - layout.readingEnvelopeTop + 10,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PostcardLetterHeading(
                  title: postcard.sender,
                  trailing: Text(postcardTimestamp(context, postcard.sentAt)),
                ),
                const SizedBox(height: 20),
                PostcardMessageText(
                  postcard: postcard,
                  style: postcardLetterStyle,
                  onRecheckTranslation: _translation.isExhausted(postcard.id)
                      ? () => setState(_translation.restart)
                      : null,
                ),
                if (_readFailed)
                  Align(
                    alignment: Alignment.centerRight,
                    child: PaperTextAction(
                      label: l10n.postcardDetailRetryMarkRead,
                      onTap: _markRead,
                    ),
                  ),
              ],
            ),
          ),
        );
        final side = (layout.size.width - layout.letterWidth) / 2;
        return AnimatedBuilder(
          animation: _opening,
          builder: (context, _) {
            final progress = _opening.value;
            final pose = PostcardOpening.poseAt(progress, layout, _seal);
            final caption = PostcardOpening.captionAt(progress);
            final controls = PostcardOpening.controlsAt(progress);
            final isOpen = progress == 1;
            return Stack(
              fit: StackFit.expand,
              children: [
                PostcardScene(
                  layout: layout,
                  pose: pose,
                  letterCrease: crease,
                  sealColor: _seal.color,
                  sealLabel: l10n.postcardOpenSealAction,
                  onSealTap: progress == 0 ? _breakSeal : null,
                  letter: ListenableBuilder(
                    listenable: _scroll,
                    builder: (context, child) => EdgeFade(
                      start: layout.letterTop - 10,
                      top: _scroll.hasClients && _scroll.offset > 0 ? 10 : 0,
                      child: child!,
                    ),
                    child: SingleChildScrollView(
                      controller: _scroll,
                      clipBehavior: Clip.none,
                      physics: isOpen
                          ? null
                          : const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        side,
                        layout.letterTop,
                        side,
                        0,
                      ),
                      child: FoldingLetter(
                        fold: pose.fold,
                        photoHeight: layout.photoHeight,
                        photos: photos,
                        body: body,
                      ),
                    ),
                  ),
                ),
                if (caption > 0)
                  PostcardStageMessage(
                    layout: layout,
                    opacity: caption,
                    title: l10n.postcardArrivedFromSender(postcard.sender),
                    detail: l10n.postcardOpenSealHint,
                  ),
                if (action != null && controls > 0)
                  Positioned(
                    left: math.max(20, side + 4),
                    right: math.max(20, side + 4),
                    bottom: layout.actionBottom,
                    child: IgnorePointer(
                      ignoring: !isOpen,
                      child: Opacity(
                        opacity: controls,
                        child: Transform.translate(
                          offset: Offset(0, 10 * (1 - controls)),
                          // 글씨를 키워 안내가 두 줄이 되면 위로 늘어난다.
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 56),
                            child: action,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}
