import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../home/presentation/view_models/home_view_model.dart';
import '../../data/providers/moment_data_providers.dart';
import '../../domain/entities/moment_management.dart';
import '../../domain/entities/moment_status.dart';
import '../../domain/entities/moment_summary.dart';
import 'moment_detail_view_model.dart';
import 'moment_list_view_model.dart';

final searchNotificationSettingsProvider =
    AsyncNotifierProvider.autoDispose<
      SearchNotificationSettingsViewModel,
      SearchNotificationSettings
    >(
      SearchNotificationSettingsViewModel.new,
      retry: (retryCount, error) => null,
    );

final class SearchNotificationSettingsViewModel
    extends AsyncNotifier<SearchNotificationSettings> {
  @override
  Future<SearchNotificationSettings> build() {
    return ref
        .watch(momentManagementRepositoryProvider)
        .getSearchNotifications();
  }

  Future<void> _pendingUpdate = Future<void>.value();

  Future<void> setEnabled(bool enabled) {
    return _save(() {
      return ref
          .read(momentManagementRepositoryProvider)
          .setSearchNotifications(enabled);
    });
  }

  Future<void> setSetting(NotificationSetting setting, bool enabled) {
    return _save(() {
      return ref
          .read(momentManagementRepositoryProvider)
          .setNotificationSetting(setting, enabled);
    });
  }

  Future<void> _save(Future<SearchNotificationSettings> Function() update) {
    final keepAlive = ref.keepAlive();
    final result = _pendingUpdate.then((_) async {
      if (!ref.mounted) return;
      final settings = await update();
      if (ref.mounted) state = AsyncData(settings);
    });
    // A failed request is reported to its caller without blocking later saves.
    _pendingUpdate = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return result.whenComplete(keepAlive.close);
  }
}

final momentManagementViewModelProvider = Provider(
  (ref) => MomentManagementViewModel(ref),
);

final class MomentManagementViewModel {
  MomentManagementViewModel(this._ref);
  final Ref _ref;

  Future<MomentDeletionResult> deleteSearchingMoment(
    MomentSummary moment,
  ) async {
    if (moment.status != MomentStatus.searching) {
      throw StateError('탐색 중인 사진만 이 메뉴에서 삭제할 수 있습니다.');
    }
    final repository = _ref.read(momentManagementRepositoryProvider);
    await repository.deletePhoto(moment.photoId);
    _ref.invalidate(momentListViewModelProvider);
    _ref.invalidate(momentDetailViewModelProvider(moment.photoId));
    _ref.invalidate(homeViewModelProvider);
    bool? canRegisterToday;
    try {
      canRegisterToday = await repository.canRegisterToday();
    } catch (_) {
      // 보조 조회 실패를 삭제 실패로 취급하거나 동일 삭제를 다시 요청하지 않는다.
    }
    final now = DateTime.now();
    final registeredAt = moment.registeredAt.toLocal();
    return MomentDeletionResult(
      wasTodayPhoto:
          registeredAt.year == now.year &&
          registeredAt.month == now.month &&
          registeredAt.day == now.day,
      canRegisterToday: canRegisterToday,
    );
  }
}
