import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/services.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/accessibility/reduced_motion.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/core/widgets/dalm_button.dart';
import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/features/postcard/data/postcard_draft_preferences.dart';
import 'package:dalm/features/postcard/presentation/view_models/postcard_write_view_model.dart';
import 'package:dalm/features/postcard/presentation/postcard_language.dart';
import 'package:dalm/features/postcard/presentation/routes/postcard_routes.dart';
import 'package:dalm/features/postcard/presentation/widgets/postcard_envelope.dart';
import 'package:dalm/features/postcard/presentation/widgets/postcard_letter.dart';
import 'package:dalm/features/postcard/presentation/widgets/postcard_scene.dart';
import 'package:dalm/features/postcard/presentation/widgets/postcard_seal.dart';
import 'package:dalm/features/postcard/presentation/widgets/postcard_stage.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dalm/core/widgets/dalm_entrance.dart';
import 'package:dalm/core/widgets/dalm_word_text.dart';
import 'package:go_router/go_router.dart';

/// 편지지에 엽서를 쓰고, 다 보내면 접어서 봉투에 넣고 왁스로 봉하는 화면.
class PostcardWriteScreen extends ConsumerStatefulWidget {
  const PostcardWriteScreen({super.key, required this.matchId});

  final String matchId;

  @override
  ConsumerState<PostcardWriteScreen> createState() =>
      _PostcardWriteScreenState();
}

class _PostcardWriteScreenState extends ConsumerState<PostcardWriteScreen>
    with SingleTickerProviderStateMixin {
  static const _maxLength = 200;
  static const _seal = PostcardSeal.basic;
  static const _draftDelay = Duration(milliseconds: 500);
  final _messageController = TextEditingController();
  // 안내를 이 화면 안에만 띄운다. 앱 전체에 띄우면 화면을 나간 뒤에도
  // '다시 시도'가 남아, 이미 사라진 화면의 글을 보내려 한다.
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  late final AppLifecycleListener _lifecycle;
  late final AnimationController _sealing = AnimationController(
    vsync: this,
    duration: PostcardSealing.duration,
  )..addListener(_feelStamp);
  bool _feltStamp = false;
  Timer? _draftTimer;
  String _savedDraft = '';
  bool _sent = false;

  @override
  void initState() {
    super.initState();
    _messageController.addListener(_scheduleDraftSave);
    // 앱이 뒤로 간 채 종료될 수 있어 그 전에 저장한다.
    _lifecycle = AppLifecycleListener(onInactive: _saveDraft);
    unawaited(_restoreDraft());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    PostcardScene.precache(context, _seal);
  }

  @override
  void dispose() {
    // 뒤로 가기, 화면 밀기, 알림으로 옮겨 가기 모두 여기를 지난다.
    _saveDraft();
    _lifecycle.dispose();
    _sealing.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _restoreDraft() async {
    final draft = await PostcardDraftPreferences.read(widget.matchId);
    // 그사이 쓰기 시작했으면 지금 쓰는 글을 남긴다.
    if (!mounted || draft == null || _messageController.text.isNotEmpty) return;
    _savedDraft = draft.text;
    _messageController.value = TextEditingValue(
      text: draft.text,
      selection: TextSelection.collapsed(offset: draft.text.length),
    );
    await _clearAnswered(draft);
  }

  Future<void> _retryLoad() async {
    await ref
        .read(postcardWriteViewModelProvider(widget.matchId).notifier)
        .retryLoad();
    // 처음 열 때는 매칭을 받지 못해 확인하지 못했다.
    final draft = await PostcardDraftPreferences.read(widget.matchId);
    if (mounted && draft != null) await _clearAnswered(draft);
  }

  Future<void> _clearAnswered(PostcardDraft draft) async {
    // 응답만 받지 못하고 실제로는 전해진 글이면, 다시 내 차례가 됐을 때
    // 다음 답장 칸에 남기지 않는다.
    final attempt = draft.attempt;
    if (attempt == null || attempt.content != draft.text.trim()) return;
    final answered = await ref
        .read(postcardWriteViewModelProvider(widget.matchId).notifier)
        .wasDeliveredAndAnswered(attempt);
    if (answered && mounted && _messageController.text == draft.text) {
      _messageController.clear();
      _saveDraft();
    }
  }

  void _scheduleDraftSave() {
    if (_messageController.text == _savedDraft) return;
    _draftTimer?.cancel();
    _draftTimer = Timer(_draftDelay, _saveDraft);
  }

  void _saveDraft() {
    _draftTimer?.cancel();
    final text = _messageController.text;
    // 보낸 글을 화면이 닫히면서 초안으로 되살리지 않는다.
    if (_sent || text == _savedDraft) return;
    _savedDraft = text;
    unawaited(PostcardDraftPreferences.save(widget.matchId, text));
  }

  Future<void> _send() async {
    // 키보드가 내려가는 사이 위쪽 보내기를 한 번 더 눌러도 두 장을 보내지 않는다.
    if (_sent) return;
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

    _saveDraft();
    FocusManager.instance.primaryFocus?.unfocus();
    _messengerKey.currentState?.hideCurrentSnackBar();
    await ref
        .read(postcardWriteViewModelProvider(widget.matchId).notifier)
        .send(message);
  }

  /// 발송 결과를 화면에 옮긴다. 보내는 중에 나갔다가 다시 연 화면도 결과를
  /// 받아야 해서, [_send]의 반환값 대신 상태를 본다.
  void _onWriteStateChanged(
    AsyncValue<PostcardWriteState>? previous,
    AsyncValue<PostcardWriteState> next,
  ) {
    final state = next.value;
    if (state == null || identical(state, previous?.value)) return;

    if (state.sentPostcard != null) {
      _sealLetter();
      return;
    }

    final errorMessage = state.sendErrorMessage;
    if (errorMessage == null) return;
    final l10n = context.l10n;
    _messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          action: switch (state.sendErrorAction) {
            PostcardSendErrorAction.retry => SnackBarAction(
              label: l10n.commonRetry,
              onPressed: _send,
            ),
            PostcardSendErrorAction.viewSent => SnackBarAction(
              label: l10n.postcardWriteViewSent,
              // 뒤로 오면 쓰던 글이 그대로 있도록 위에 연다.
              onPressed: () => context.push<void>(
                PostcardRouteLocations.thread(widget.matchId),
              ),
            ),
            null => null,
          },
        ),
      );
  }

  /// 보낸 편지를 접어 봉투에 넣고 봉한다. 화면은 사용자가 나갈 때까지 둔다.
  void _sealLetter() {
    if (_sent) return;
    setState(() => _sent = true);
    if (prefersReducedMotion(context)) {
      _sealing.value = 1;
    } else {
      _sealing.forward();
    }
  }

  void _feelStamp() {
    final seconds =
        _sealing.value * PostcardSealing.duration.inMilliseconds / 1000;
    if (_feltStamp || seconds < PostcardSealing.stampsAt) return;
    _feltStamp = true;
    HapticFeedback.mediumImpact();
  }

  @override
  Widget build(BuildContext context) {
    final provider = postcardWriteViewModelProvider(widget.matchId);
    final screenState = ref.watch(provider);
    ref.listen(provider, _onWriteStateChanged);
    final state = screenState.value;
    final keyboardUp =
        MediaQuery.viewInsetsOf(context).bottom > _WritingDesk.toolbarExtent;

    return ScaffoldMessenger(
      key: _messengerKey,
      child: PostcardStage(
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: ListenableBuilder(
            listenable: Listenable.merge([_sealing, _messageController]),
            builder: (context, _) => _appBar(
              context,
              // 키보드가 아래 버튼을 가리는 동안에는 위에서 보낸다.
              canSendFromBar:
                  keyboardUp &&
                  !_sent &&
                  state != null &&
                  !state.isSending &&
                  _messageController.text.trim().isNotEmpty,
            ),
          ),
        ),
        photoUrls: postcardStagePhotos(state?.detail, isLoading: true),
        child: DalmEntrance(
          // 로딩이 끝나 내용이 뜰 때 한 번 더 떠오르게 한다.
          key: ValueKey(screenState.hasValue),
          child: screenState.when(
            loading: () => const PostcardStageLoading(),
            error: (error, stackTrace) => PostcardStageFailure(
              message: _loadErrorMessage(error),
              onRetry: _retryLoad,
            ),
            data: (state) => _letter(context, state),
          ),
        ),
      ),
    );
  }

  /// 봉하는 동안에는 아무것도 두지 않고, 다 봉하면 뒤로 가기만 남긴다.
  Widget _appBar(BuildContext context, {required bool canSendFromBar}) {
    final l10n = context.l10n;
    final writing = PostcardSealing.writingAt(_sealing.value);
    final sent = PostcardSealing.sentAt(_sealing.value);
    final isWriting = writing > 0;
    final visible = isWriting ? writing : sent;
    return IgnorePointer(
      ignoring: visible < .5,
      child: ExcludeSemantics(
        excluding: visible < .5,
        child: Opacity(
          opacity: visible,
          child: DalmAppBar(
            title: isWriting ? l10n.commonWritePostcard : '',
            showBackButton: true,
            onDark: true,
            actionLabel: canSendFromBar && isWriting
                ? l10n.postcardWriteSendShort
                : null,
            onActionPressed: _send,
          ),
        ),
      ),
    );
  }

  Widget _letter(BuildContext context, PostcardWriteState state) {
    final l10n = context.l10n;
    final detail = state.detail;
    // 상대 언어가 화면 언어와 다를 때만, 번역돼 전해진다는 것을 알린다.
    final translatedInto = detail.partnerLanguage == l10n.localeName
        ? null
        : postcardLanguageName(l10n, detail.partnerLanguage);
    final notice = [
      if (translatedInto != null)
        l10n.postcardWriteTranslationHint(translatedInto),
      l10n.postcardComposePrivacyTitle,
      l10n.postcardComposePrivacyDetail,
    ].join('\n');
    final safe = MediaQuery.viewPaddingOf(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    // 외장 키보드를 쓰는 아이패드의 단축키 줄만큼은 아래 버튼을 올려 놓는다.
    final padding = safe.copyWith(
      bottom: math.max(
        safe.bottom,
        math.min(keyboard, _WritingDesk.toolbarExtent),
      ),
    );
    final heading = _heading(context, state);
    final photos = PostcardLetterPhotos(match: detail);
    final field = _messageField(context, readOnly: state.isSending || _sent);
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = PostcardSceneLayout(
          size: constraints.biggest,
          padding: padding,
        );
        final height = layout.size.height;
        final side = (layout.size.width - layout.letterWidth) / 2;
        final actionSide = math.max(20.0, side + 4);
        final noticeWidth = layout.size.width - actionSide * 2;
        final noticeScaler = _noticeScaler(
          context,
          notice,
          width: noticeWidth,
          room: _WritingDesk.noticeRoom(layout),
        );
        final desk = _WritingDesk(
          layout: layout,
          noticeHeight: _measure(
            context,
            notice,
            style: _noticeStyle,
            width: noticeWidth,
            scaler: noticeScaler,
          ).height,
          headingHeight: _headingHeight(context, layout.letterWidth - 52),
          lineHeight: _lineHeightOf(MediaQuery.textScalerOf(context)),
          keyboard: keyboard,
        );
        final body = SizedBox(
          height: height - desk.crease,
          child: Padding(
            padding: EdgeInsets.fromLTRB(26, 26, 26, height - desk.textBottom),
            child: Column(
              children: [
                heading,
                const SizedBox(height: 20),
                Expanded(
                  // 칸이 한 줄보다 낮으면 커서를 따라 내려가지 못한다.
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: math.max(
                      1,
                      desk.fieldHeight / _WritingDesk.minFieldHeight,
                    ),
                    child: field,
                  ),
                ),
              ],
            ),
          ),
        );
        return AnimatedBuilder(
          animation: _sealing,
          builder: (context, _) {
            final progress = _sealing.value;
            final writing =
                PostcardSealing.writingAt(progress) * (1 - desk.keyboardUp);
            final sent = PostcardSealing.sentAt(progress);
            final pose = PostcardSealing.poseAt(
              progress,
              layout,
              _seal,
              writingEnvelopeTop: desk.envelopeTop,
              writingEnvelopeScale: desk.envelopeScale,
              writingCrease: desk.crease,
            );
            return Stack(
              fit: StackFit.expand,
              children: [
                PostcardScene(
                  layout: layout,
                  pose: pose,
                  letterCrease: desk.crease,
                  letter: Stack(
                    children: [
                      Positioned(
                        left: side,
                        right: side,
                        top: layout.letterTop,
                        child: FoldingLetter(
                          fold: pose.fold,
                          photoHeight: desk.photoHeight,
                          photos: Opacity(
                            opacity: desk.photoOpacity,
                            child: photos,
                          ),
                          body: body,
                        ),
                      ),
                    ],
                  ),
                ),
                if (writing > 0) ...[
                  Positioned(
                    left: actionSide,
                    right: actionSide,
                    bottom: height - layout.actionTop + 10,
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: writing,
                        child: Text(
                          notice,
                          textScaler: noticeScaler,
                          style: _noticeStyle,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: actionSide,
                    right: actionSide,
                    bottom: layout.actionBottom,
                    child: IgnorePointer(
                      ignoring: _sent,
                      child: Opacity(
                        opacity: writing,
                        child: ValueListenableBuilder(
                          valueListenable: _messageController,
                          builder: (context, value, _) => DalmButton(
                            label: l10n.postcardWriteSend,
                            onPressed: value.text.trim().isEmpty ? null : _send,
                            isLoading: state.isSending,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                if (sent > 0)
                  PostcardStageMessage(
                    layout: layout,
                    opacity: sent,
                    drop: 10 * (1 - sent),
                    title: l10n.postcardSentTitle,
                    detail: l10n.postcardSentDetail,
                    announce: true,
                  ),
              ],
            );
          },
        );
      },
    );
  }

  static final _noticeStyle = DalmTypography.body.copyWith(
    fontSize: 13,
    height: 19 / 13,
    color: const Color(0xFF5F5A52),
  );

  static double _lineHeightOf(TextScaler scaler) =>
      scaler.scale(postcardLetterStyle.fontSize!) * postcardLetterStyle.height!;

  /// 안내는 봉투 위에 들어가야 해서 글씨 키우기를 1.3배까지만 따르고, 그래도 넘치면
  /// 맞을 때까지 줄인다.
  static TextScaler _noticeScaler(
    BuildContext context,
    String notice, {
    required double width,
    required double room,
  }) {
    final scaler = MediaQuery.textScalerOf(context);
    for (final limit in const [1.3, 1.2, 1.1]) {
      final limited = scaler.clamp(maxScaleFactor: limit);
      final size = _measure(
        context,
        notice,
        style: _noticeStyle,
        width: width,
        scaler: limited,
      );
      if (size.height <= room) return limited;
    }
    return scaler.clamp(maxScaleFactor: 1);
  }

  /// 받는 사람과 글자 수 줄의 높이. 쓰는 동안 바뀌지 않게 글자 수가 가장 길 때로 잰다.
  static double _headingHeight(BuildContext context, double width) {
    final scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: _headingMaxScale);
    final title = _measure(
      context,
      context.l10n.postcardComposeTo,
      style: PostcardLetterHeading.titleStyle,
      width: width,
      scaler: scaler,
    );
    final count = _measure(
      context,
      '$_maxLength / $_maxLength',
      style: PostcardLetterHeading.trailingStyle.merge(_countStyle),
      width: width,
      scaler: scaler,
    );
    final isOneLine =
        title.width + PostcardLetterHeading.spacing + count.width <= width;
    return isOneLine
        ? math.max(title.height, count.height)
        : title.height + count.height;
  }

  /// 글씨 크기에 맞춰 봉투와 편지지를 놓으려고 글의 크기를 미리 잰다.
  static Size _measure(
    BuildContext context,
    String text, {
    required TextStyle style,
    required double width,
    required TextScaler scaler,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      textScaler: scaler,
      locale: Localizations.maybeLocaleOf(context),
    )..layout(maxWidth: width);
    final size = painter.size;
    painter.dispose();
    return size;
  }

  static const _headingMaxScale = 1.5;
  static const _countStyle = TextStyle(
    fontWeight: FontWeight.w600,
    color: DalmColors.textPrimary,
  );

  Widget _heading(BuildContext context, PostcardWriteState state) {
    // 글자 수는 쓸 때마다 바뀌므로 이 부분만 다시 그린다.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: _headingMaxScale,
      child: PostcardLetterHeading(
        title: context.l10n.postcardComposeTo,
        trailing: ValueListenableBuilder(
          valueListenable: _messageController,
          builder: (context, value, _) => Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '${value.text.length}', style: _countStyle),
                const TextSpan(text: ' / $_maxLength'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _messageField(BuildContext context, {required bool readOnly}) {
    return _OverflowFade(
      child: TextField(
        key: const Key('postcardMessageField'),
        controller: _messageController,
        maxLength: _maxLength,
        maxLines: null,
        expands: true,
        readOnly: readOnly,
        textAlignVertical: TextAlignVertical.top,
        textInputAction: TextInputAction.done,
        cursorColor: _seal.color,
        style: postcardLetterStyle,
        decoration: InputDecoration(
          counterText: '',
          border: InputBorder.none,
          contentPadding: EdgeInsets.zero,
          // 어디에 쓰는지 알 수 있게 첫 줄에 안내를 둔다.
          hint: DalmWordText(
            context.l10n.postcardComposeHint,
            maxLines: 3,
            style: postcardLetterStyle.copyWith(color: DalmColors.textDisabled),
          ),
        ),
      ),
    );
  }

  String _loadErrorMessage(Object error) {
    // 서버 응답을 읽지 못한 오류의 원문은 사용자에게 뜻이 없다.
    return error is NetworkException
        ? error.message
        : context.l10n.matchDetailLoadFailed;
  }
}

/// 글이 칸보다 길어 가려진 쪽 끝만 흐리게 해, 더 있다는 것을 보여 준다.
class _OverflowFade extends StatefulWidget {
  const _OverflowFade({required this.child});

  final Widget child;

  @override
  State<_OverflowFade> createState() => _OverflowFadeState();
}

class _OverflowFadeState extends State<_OverflowFade> {
  bool _hasAbove = false;
  bool _hasBelow = false;

  bool _update(ScrollMetrics metrics) {
    final hasAbove = metrics.extentBefore > .5;
    final hasBelow = metrics.extentAfter > .5;
    if (hasAbove != _hasAbove || hasBelow != _hasBelow) {
      setState(() {
        _hasAbove = hasAbove;
        _hasBelow = hasBelow;
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (notification) => _update(notification.metrics),
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (notification) => _update(notification.metrics),
          child: EdgeFade(
            top: _hasAbove ? 10 : 0,
            bottom: _hasBelow ? 10 : 0,
            child: widget.child,
          ),
        ),
      );
}

/// 쓰는 동안 편지지와 봉투가 놓일 자리.
///
/// 화면이 짧거나 글씨가 크면 사진 쪽을 줄여 글 쓸 자리를 남기고, 키보드가 올라오면 봉투를
/// 아래로 치우고 편지지를 키보드 위까지 쓴다.
class _WritingDesk {
  _WritingDesk({
    required PostcardSceneLayout layout,
    required double noticeHeight,
    required double headingHeight,
    required double lineHeight,
    required double keyboard,
  }) : keyboardUp = ((keyboard - toolbarExtent) / 100).clamp(0.0, 1.0),
       _headingExtent = 26 + headingHeight + 20 {
    final unit = layout.unit;
    final height = layout.size.height;
    final noticeTop = layout.actionTop - 10 - noticeHeight;
    // 안내가 길면 봉투를 키워, 가운데 파인 곳이 안내에 걸치지 않게 한다.
    envelopeScale =
        ((height + 2 - noticeTop + _noticeGap) / (_belowNotch * unit)).clamp(
          PostcardSceneLayout.writingScale,
          _maxEnvelopeScale(layout),
        );
    final restingTop = math.max(
      noticeTop - _noticeGap - 122 * envelopeScale * unit,
      height + 2 - postcardEnvelopeSize.height * envelopeScale * unit,
    );
    // 봉투 앞쪽이 파인 곳이라, 글은 봉투 위쪽 끝보다 조금 더 아래까지 보인다.
    final restingBottom =
        restingTop +
        (60 + 122 * (envelopeScale - PostcardSceneLayout.writingScale)) * unit;
    final restingPhoto =
        (restingBottom - layout.letterTop - _headingExtent - _textHeight).clamp(
          layout.compactPhotoHeight,
          layout.photoHeight,
        );
    // 두 줄은 보여야 쓰는 곳을 따라 움직인다. 사진이 띠처럼 얇아질 바에는 치운다.
    final typingBottom = height - keyboard - 12;
    final typingRoom =
        typingBottom - layout.letterTop - _headingExtent - 2 * lineHeight;
    final typingPhoto = typingRoom < _minPhotoHeight
        ? 0.0
        : math.min(typingRoom, layout.compactPhotoHeight);
    photoHeight = lerpDouble(restingPhoto, typingPhoto, keyboardUp)!;
    crease = layout.letterTop + photoHeight;
    envelopeTop = lerpDouble(restingTop, height + 40, keyboardUp)!;
    textBottom = math.max(
      lerpDouble(restingBottom, typingBottom, keyboardUp)!,
      crease + _headingExtent + minFieldHeight,
    );
  }

  /// 봉투를 가장 크게 키웠을 때, 파인 곳 아래로 안내를 놓을 수 있는 높이.
  static double noticeRoom(PostcardSceneLayout layout) =>
      layout.actionTop -
      10 -
      _noticeGap -
      (layout.size.height +
          2 -
          _belowNotch * _maxEnvelopeScale(layout) * layout.unit);

  /// 젖혀 둔 덮개가 편지지 위로 나와 제목을 가리지 않는 가장 큰 배율.
  static double _maxEnvelopeScale(PostcardSceneLayout layout) => math.max(
    PostcardSceneLayout.writingScale,
    (layout.size.height + 2 - layout.letterTop) /
        ((postcardEnvelopeSize.height + 142) * layout.unit),
  );

  /// 이보다 낮으면 키보드가 아니라 아이패드의 단축키 줄로 본다.
  static const toolbarExtent = 100.0;

  /// 글씨를 키우지 않은 한 줄(38)보다 조금 높다.
  static const minFieldHeight = 42.0;

  /// 봉투 가운데 파인 끝에서 봉투 아래까지.
  static const _belowNotch = 121.0;
  static const _noticeGap = 5.0;

  /// 넉넉할 때 보이는 다섯 줄.
  static const _textHeight = 190.0;

  /// 사진이 사진으로 보이는 가장 낮은 높이.
  static const _minPhotoHeight = 64.0;

  /// 편지지의 위쪽 여백과, 받는 사람과 글자 수 줄이 차지하는 높이.
  final double _headingExtent;

  /// 키보드가 올라온 정도.
  final double keyboardUp;
  late final double photoHeight;
  late final double crease;
  late final double envelopeTop;
  late final double envelopeScale;
  late final double textBottom;

  /// 글을 쓰는 칸의 높이.
  double get fieldHeight => textBottom - crease - _headingExtent;

  /// 사진을 치울 때 얇은 띠가 남지 않게 먼저 옅어진다.
  double get photoOpacity =>
      ((photoHeight - 36) / (_minPhotoHeight - 36)).clamp(0.0, 1.0);
}
