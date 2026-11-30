import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/network_exception.dart';
import '../../data/providers/safety_data_providers.dart';

final blockUserViewModelProvider =
    NotifierProvider.autoDispose<BlockUserViewModel, BlockUserState>(
      BlockUserViewModel.new,
    );

final class BlockUserState {
  const BlockUserState({this.isBlocking = false, this.errorMessage});

  final bool isBlocking;
  final String? errorMessage;
}

final class BlockUserViewModel extends Notifier<BlockUserState> {
  @override
  BlockUserState build() => const BlockUserState();

  Future<bool> block(String userId) async {
    if (state.isBlocking) return false;

    state = const BlockUserState(isBlocking: true);

    try {
      await ref.read(safetyRepositoryProvider).blockUser(userId);
      if (!ref.mounted) return true;

      state = const BlockUserState();
      return true;
    } catch (error) {
      if (!ref.mounted) return false;

      state = BlockUserState(errorMessage: _messageFor(error));
      return false;
    }
  }

  String _messageFor(Object error) {
    if (error is! NetworkException) {
      return '사용자를 차단하는 중 오류가 발생했습니다.';
    }

    return switch (error.statusCode) {
      400 || 422 => '차단할 사용자 정보를 확인해주세요.',
      403 => '해당 사용자를 차단할 수 없습니다.',
      404 => '차단할 사용자를 찾을 수 없습니다.',
      409 => '이미 차단한 사용자입니다.',
      _ => error.message,
    };
  }
}
