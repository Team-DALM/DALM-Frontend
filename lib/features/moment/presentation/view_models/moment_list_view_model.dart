import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/moment_data_providers.dart';
import '../../domain/entities/moment_status.dart';
import 'moment_list_state.dart';

final momentMonthProvider = NotifierProvider<MomentMonth, String?>(
  MomentMonth.new,
);

class MomentMonth extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? month) => state = month;
}

/// 상태별 순간 목록 ViewModel을 생성한다.
///
/// MomentStatus를 family 매개변수로 받아서
/// 탐색 중, 발견, 만료 목록을 각각 독립적으로 관리한다.
final momentListViewModelProvider =
    AsyncNotifierProvider.family<
      MomentListViewModel,
      MomentListState,
      MomentStatus
    >(MomentListViewModel.new);

final class MomentListViewModel extends AsyncNotifier<MomentListState> {
  MomentListViewModel(this._status);

  final MomentStatus _status;
  int _generation = 0;

  String? get _month =>
      _status == MomentStatus.hidden ? null : ref.read(momentMonthProvider);

  @override
  Future<MomentListState> build() async {
    _generation++;
    final repository = ref.watch(momentRepositoryProvider);
    final month = _status == MomentStatus.hidden
        ? null
        : ref.watch(momentMonthProvider);

    final page = await repository.getMoments(status: _status, month: month);

    return MomentListState.fromPage(page);
  }

  /// 현재 상태의 목록을 새로고침한다.
  Future<void> refresh() async {
    final currentState = state.value;

    /// 다음 페이지를 불러오는 도중에는 새로고침 요청을 무시한다.
    if (currentState?.isLoadingMore ?? false) {
      return;
    }

    state = const AsyncLoading();

    final generation = ++_generation;
    final result = await AsyncValue.guard(() async {
      final repository = ref.read(momentRepositoryProvider);

      final page = await repository.getMoments(status: _status, month: _month);

      return MomentListState.fromPage(page);
    });
    if (ref.mounted && generation == _generation) state = result;
  }

  /// 현재 목록 뒤에 다음 페이지를 추가한다.
  Future<void> loadMore() async {
    final currentState = state.value;

    /// 최초 조회가 끝나지 않았거나, 오류 상태이면 실행하지 않는다.
    if (currentState == null) {
      return;
    }

    /// 이미 다음 페이지를 불러오고 있으면 중복 요청하지 않는다.
    if (currentState.isLoadingMore) {
      return;
    }

    /// 다음 페이지가 없으면 요청하지 않는다.
    if (!currentState.hasNext) {
      return;
    }

    final nextCursor = currentState.nextCursor;

    /// 다음 페이지가 있다고 했지만 cursor가 없으면, 잘못된 응답으로 판단하고 요청하지 않는다.
    if (nextCursor == null) {
      return;
    }

    final generation = _generation;
    state = AsyncData(currentState.startLoadingMore());

    try {
      final repository = ref.read(momentRepositoryProvider);

      final nextPage = await repository.getMoments(
        status: _status,
        cursor: nextCursor,
        month: _month,
      );

      if (!ref.mounted || generation != _generation) return;
      state = AsyncData(currentState.appendPage(nextPage));
    } catch (error, stackTrace) {
      if (!ref.mounted || generation != _generation) return;
      state = AsyncData(currentState.stopLoadingMore());

      Error.throwWithStackTrace(error, stackTrace);
    }
  }
}
