import 'dart:async';
import 'dart:math';

import 'package:dalm/l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/network_exception.dart';
import '../../../match/data/providers/match_data_providers.dart';
import '../../../match/domain/entities/match_detail.dart';
import '../../data/postcard_draft_preferences.dart';
import '../../data/providers/postcard_data_providers.dart';
import '../../domain/entities/postcard.dart';
import '../../../match/presentation/view_models/match_detail_view_model.dart';
import '../../domain/postcard_repository.dart' show PostcardFolder;
import '../postcard_providers.dart' as archive;
import '../postcard_providers.dart' show postcardConversationProvider;

typedef IdempotencyKeyGenerator = String Function();

final idempotencyKeyGeneratorProvider = Provider<IdempotencyKeyGenerator>((
  ref,
) {
  return _generateUuidV4;
});

final postcardWriteViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<PostcardWriteViewModel, PostcardWriteState, String>(
      PostcardWriteViewModel.new,
      // 자동 재시도하는 동안은 로딩만 보이므로, 바로 '다시 시도'를 보여 준다.
      retry: (_, _) => null,
    );

/// 보내지 못했다는 안내에 함께 두는 행동.
enum PostcardSendErrorAction { retry, viewSent }

final class PostcardWriteState {
  const PostcardWriteState({
    required this.detail,
    this.isSending = false,
    this.sentPostcard,
    this.sendErrorMessage,
    this.sendErrorAction,
  });

  final MatchDetail detail;
  final bool isSending;

  /// 방금 보낸 엽서. 있으면 쓰기 화면을 닫는다.
  final Postcard? sentPostcard;
  final String? sendErrorMessage;

  /// 다시 눌러도 달라질 것이 없는 오류면 null.
  final PostcardSendErrorAction? sendErrorAction;
}

final class PostcardWriteViewModel extends AsyncNotifier<PostcardWriteState> {
  PostcardWriteViewModel(this.matchId);

  final String matchId;
  PostcardSendAttempt? _attempt;

  /// 같은 글이라도 이보다 오래된 키는 쓰지 않는다. 그사이 답장이 오갔으면 서버가
  /// 옛 엽서를 돌려줘 새로 보낸 것처럼 보이기 때문이다. 새 키로 보내면 서버가
  /// 차례를 다시 확인하므로 두 번 가지 않는다.
  static const _keyLifetime = Duration(minutes: 10);

  @override
  Future<PostcardWriteState> build() async {
    final repository = ref.watch(matchRepositoryProvider);
    unawaited(_restoreAttempt());
    final detail = await repository.getMatchDetail(matchId);

    return PostcardWriteState(detail: detail);
  }

  /// 보내는 중에 앱이 꺼졌어도, 같은 글을 다시 보내면 같은 키를 쓴다.
  Future<void> _restoreAttempt() async {
    final draft = await PostcardDraftPreferences.read(matchId);
    _attempt ??= draft?.attempt;
  }

  /// 휴대폰과 서버의 시계가 이만큼 달라도 같은 때로 본다. 길게 잡으면 조금 전에
  /// 보낸 같은 글을 이번에 보낸 것으로 잘못 본다.
  static const _clockTolerance = Duration(seconds: 30);

  /// 결과를 받지 못한 [attempt]가 실제로는 전해졌고, 답장까지 와서 다시 내
  /// 차례인지. 확인하지 못하면 false.
  ///
  /// 아직 답장을 기다리는 중이면 글을 그대로 둔다. 같은 글을 다시 보내면 서버가
  /// 이미 전해진 엽서를 돌려줘 보낸 것으로 마무리된다.
  Future<bool> wasDeliveredAndAnswered(PostcardSendAttempt attempt) async {
    try {
      final detail = (await future).detail;
      if (detail.postcardPermission != PostcardPermission.canSend) return false;

      final page = await ref
          .read(archive.postcardRepositoryProvider)
          .list(PostcardFolder.sent, matchId: matchId);
      // 확인하는 동안 보내기를 눌렀으면 보내는 글을 건드리지 않는다.
      final current = state.value;
      if (current == null ||
          current.isSending ||
          (_attempt != null && _attempt!.key != attempt.key)) {
        return false;
      }

      final since = attempt.at.subtract(_clockTolerance);
      final delivered = page.items.any(
        (sent) => sent.content == attempt.content && sent.sentAt.isAfter(since),
      );
      if (delivered) _attempt = null;
      return delivered;
    } on Object {
      return false;
    }
  }

  PostcardSendAttempt _attemptFor(String content) {
    final last = _attempt;
    final now = DateTime.now();
    if (last != null &&
        last.content == content &&
        now.difference(last.at) < _keyLifetime) {
      return last;
    }
    return (
      content: content,
      key: ref.read(idempotencyKeyGeneratorProvider)(),
      at: now,
    );
  }

  Future<void> retryLoad() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(matchRepositoryProvider);
      final detail = await repository.getMatchDetail(matchId);

      return PostcardWriteState(detail: detail);
    });
  }

  Future<Postcard?> send(String content) async {
    if (!state.hasValue) return null;

    final current = state.requireValue;
    if (current.isSending) return null;

    final trimmedContent = content.trim();
    if (trimmedContent.isEmpty || trimmedContent.length > 200) {
      state = AsyncData(
        PostcardWriteState(
          detail: current.detail,
          sendErrorMessage: DalmL10n.current.postcardWriteErrorLength,
        ),
      );
      return null;
    }

    final attempt = _attempt = _attemptFor(trimmedContent);
    unawaited(
      PostcardDraftPreferences.save(matchId, trimmedContent, attempt: attempt),
    );
    // 보내는 중에 화면을 떠나도 결과를 받아 초안과 대화를 정리한다.
    // 그사이 다시 열면 보내는 중인 상태가 이어져 두 번 보내지 않는다.
    final keepAlive = ref.keepAlive();
    state = AsyncData(
      PostcardWriteState(detail: current.detail, isSending: true),
    );

    try {
      final postcard = await ref
          .read(postcardRepositoryProvider)
          .sendPostcard(
            matchId: matchId,
            content: trimmedContent,
            idempotencyKey: attempt.key,
          );

      _attempt = null;
      unawaited(PostcardDraftPreferences.remove(matchId));
      if (ref.mounted) {
        _refreshConversation();
        state = AsyncData(
          PostcardWriteState(detail: current.detail, sentPostcard: postcard),
        );
      }

      return postcard;
    } catch (error) {
      if (ref.mounted) {
        // 409는 화면이 아는 차례가 서버와 다르다는 뜻이라 실제 대화를 다시 받는다.
        if (error is NetworkException && error.statusCode == 409) {
          _refreshConversation();
        }
        final (message, action) = _failureFor(error);
        state = AsyncData(
          PostcardWriteState(
            detail: current.detail,
            sendErrorMessage: message,
            sendErrorAction: action,
          ),
        );
      }
      return null;
    } finally {
      keepAlive.close();
    }
  }

  void _refreshConversation() {
    // 엽서함 목록은 해당 탭으로 돌아올 때 refreshRouteData에서 갱신한다.
    ref.invalidate(postcardConversationProvider(matchId));
    ref.invalidate(matchDetailViewModelProvider(matchId));
  }

  (String, PostcardSendErrorAction?) _failureFor(Object error) {
    final l10n = DalmL10n.current;
    const retry = PostcardSendErrorAction.retry;
    if (error is! NetworkException) {
      return (l10n.postcardWriteErrorGeneric, retry);
    }

    return switch ((error.statusCode, error.code)) {
      // 무엇을 고칠지는 서버 문구에만 있다.
      (422, 'POSTCARD_PROFANITY_NOT_ALLOWED') => (error.message, null),
      (400 || 422, _) => (l10n.postcardWriteErrorContent, retry),
      (403, _) => (l10n.postcardWriteErrorForbidden, retry),
      (404, _) => (l10n.postcardWriteErrorMatchNotFound, retry),
      // 앞서 보낸 엽서가 이미 전해졌고, 지금 쓴 글은 가지 않았다.
      (409, 'POSTCARD_REPLY_NOT_RECEIVED' || 'POSTCARD_ALREADY_SENT') => (
        l10n.postcardWriteErrorAlreadySent,
        PostcardSendErrorAction.viewSent,
      ),
      (409, 'POSTCARD_ORDER_NOT_ALLOWED') => (
        l10n.matchPostcardWaitingFirstDescription,
        null,
      ),
      (409, 'USER_BLOCKED') => (l10n.matchPostcardBlocked, null),
      (409, _) => (l10n.postcardWriteErrorConflict, retry),
      _ => (error.message, retry),
    };
  }
}

String _generateUuidV4() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));

  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;

  final hex = bytes.map((value) => value.toRadixString(16).padLeft(2, '0'));
  final parts = hex.toList(growable: false);

  return '${parts.sublist(0, 4).join()}'
      '-${parts.sublist(4, 6).join()}'
      '-${parts.sublist(6, 8).join()}'
      '-${parts.sublist(8, 10).join()}'
      '-${parts.sublist(10, 16).join()}';
}
