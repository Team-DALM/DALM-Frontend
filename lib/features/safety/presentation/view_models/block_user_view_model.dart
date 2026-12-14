import 'package:dalm/l10n/l10n.dart';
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
    final l10n = DalmL10n.current;
    if (error is! NetworkException) {
      return l10n.safetyBlockErrorGeneric;
    }

    return switch (error.statusCode) {
      400 || 422 => l10n.safetyBlockErrorCheckUser,
      403 => l10n.safetyBlockErrorNotAllowed,
      404 => l10n.safetyBlockErrorNotFound,
      409 => l10n.safetyBlockErrorAlreadyBlocked,
      _ => error.message,
    };
  }
}
