import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/network_exception.dart';
import '../../../match/data/providers/match_data_providers.dart';
import '../../../match/domain/entities/match_detail.dart';
import '../../data/providers/postcard_data_providers.dart';
import '../../domain/entities/postcard.dart';
import '../../../match/presentation/view_models/match_detail_view_model.dart';
import '../postcard_providers.dart'
    show postcardArchiveProvider, postcardConversationProvider;

typedef IdempotencyKeyGenerator = String Function();

final idempotencyKeyGeneratorProvider = Provider<IdempotencyKeyGenerator>((
  ref,
) {
  return _generateUuidV4;
});

final postcardWriteViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<PostcardWriteViewModel, PostcardWriteState, String>(
      PostcardWriteViewModel.new,
    );

final class PostcardWriteState {
  const PostcardWriteState({
    required this.detail,
    this.isSending = false,
    this.sendErrorMessage,
  });

  final MatchDetail detail;
  final bool isSending;
  final String? sendErrorMessage;

  PostcardWriteState copyWith({
    bool? isSending,
    String? sendErrorMessage,
    bool clearSendError = false,
  }) {
    return PostcardWriteState(
      detail: detail,
      isSending: isSending ?? this.isSending,
      sendErrorMessage: clearSendError
          ? null
          : sendErrorMessage ?? this.sendErrorMessage,
    );
  }
}

final class PostcardWriteViewModel extends AsyncNotifier<PostcardWriteState> {
  PostcardWriteViewModel(this.matchId);

  final String matchId;
  String? _idempotencyKey;

  @override
  Future<PostcardWriteState> build() async {
    final repository = ref.watch(matchRepositoryProvider);
    final detail = await repository.getMatchDetail(matchId);

    return PostcardWriteState(detail: detail);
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
        current.copyWith(sendErrorMessage: '엽서 내용은 1자 이상 200자 이하로 입력해주세요.'),
      );
      return null;
    }

    _idempotencyKey ??= ref.read(idempotencyKeyGeneratorProvider)();
    state = AsyncData(current.copyWith(isSending: true, clearSendError: true));

    try {
      final postcard = await ref
          .read(postcardRepositoryProvider)
          .sendPostcard(
            matchId: matchId,
            content: trimmedContent,
            idempotencyKey: _idempotencyKey!,
          );

      if (ref.mounted) {
        ref.invalidate(postcardArchiveProvider);
        ref.invalidate(postcardConversationProvider(matchId));
        ref.invalidate(matchDetailViewModelProvider(matchId));
        state = AsyncData(current.copyWith(isSending: false));
      }

      return postcard;
    } catch (error) {
      if (ref.mounted) {
        state = AsyncData(
          current.copyWith(
            isSending: false,
            sendErrorMessage: _messageFor(error),
          ),
        );
      }
      return null;
    }
  }

  String _messageFor(Object error) {
    if (error is! NetworkException) {
      return '엽서를 보내는 중 오류가 발생했습니다. 다시 시도해주세요.';
    }

    return switch (error.statusCode) {
      400 || 422 => '엽서 내용을 확인해주세요.',
      403 => '이 매칭에는 엽서를 보낼 수 없습니다.',
      404 => '매칭 정보를 찾을 수 없습니다.',
      409 => '이미 엽서를 보냈거나 처리 중인 요청입니다.',
      _ => error.message,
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
