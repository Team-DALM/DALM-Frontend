import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/token_storage_provider.dart';
import '../../../match/presentation/view_models/match_detail_view_model.dart';
import '../../data/providers/moment_data_providers.dart';
import '../../domain/entities/moment_page.dart';
import '../../domain/entities/moment_status.dart';
import '../../domain/entities/moment_summary.dart';
import 'moment_list_state.dart';

final momentMonthProvider = NotifierProvider<MomentMonth, String?>(
  MomentMonth.new,
);

class MomentMonth extends Notifier<String?> {
  @override
  String? build() {
    // 계정이 바뀌면 앞 사람이 고른 달로 열지 않는다.
    ref.watch(accountSessionProvider);
    return null;
  }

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

  /// 지금 보는 계정(저장소)과 월.
  Object? _source;

  String? get _month =>
      _status == MomentStatus.hidden ? null : ref.read(momentMonthProvider);

  @override
  Future<MomentListState> build() async {
    _generation++;
    final repository = ref.watch(momentRepositoryProvider);
    final month = _status == MomentStatus.hidden
        ? null
        : ref.watch(momentMonthProvider);

    final source = _source = (repository, month);
    final page = await repository.getMoments(status: _status, month: month);

    return MomentListState.fromPage(page, source: source);
  }

  /// [list]가 지금 보는 계정과 월의 목록인지. 계정이나 월이 바뀐 뒤 받지 못하면
  /// Riverpod은 앞의 목록을 오류와 함께 남겨 두므로, 화면에 쓰기 전에 확인한다.
  bool isCurrent(MomentListState list) => list.source == _source;

  /// 서버가 한 번에 주는 가장 많은 개수.
  static const _maxPageSize = 50;
  static const _pageSize = 20;

  /// 보여 주던 목록을 둔 채 다시 받는다. 받지 못했으면 false.
  ///
  /// 상세 화면에서 돌아왔을 때 이어 보던 자리가 사라지지 않도록, 이미 불러온
  /// 개수만큼 처음부터 다시 읽는다. 그 사이 지워졌거나 매칭된 순간은 빠진다.
  Future<bool> refresh() async {
    final previous = state.value;
    final before = previous != null && isCurrent(previous) ? previous : null;

    /// 다음 페이지를 불러오는 도중에는 새로고침 요청을 무시한다.
    if (before?.isLoadingMore ?? false) return true;
    if (before == null) state = const AsyncLoading();

    final generation = ++_generation;
    final result = await AsyncValue.guard(
      () => _loadFromStart(before?.items.length ?? 0),
    );
    if (!ref.mounted || generation != _generation) return true;
    final loaded = result.value;
    // 다시 받는 동안 다음 페이지를 이어 불렀으면 그 목록을 덮어쓰지 않는다.
    if (before != null && !identical(state.value, before)) {
      return loaded != null;
    }
    if (loaded != null || before == null) state = result;
    if (loaded != null) _reloadFailedMatches(loaded.items);
    return loaded != null;
  }

  Future<MomentListState> _loadFromStart(int count) async {
    final repository = ref.read(momentRepositoryProvider);
    final month = _month;
    Future<MomentPage> load(int size, [String? cursor]) =>
        repository.getMoments(
          status: _status,
          month: month,
          cursor: cursor,
          size: size.clamp(1, _maxPageSize),
        );

    var list = MomentListState.fromPage(
      await load(math.max(count, _pageSize)),
      source: _source,
    );
    while (list.items.length < count && list.hasNext) {
      final cursor = list.nextCursor;
      if (cursor == null) break;
      final loadedCount = list.items.length;
      list = list.appendPage(await load(count - loadedCount, cursor));
      // 같은 항목만 되풀이해 오면 끝나지 않으므로 멈춘다.
      if (list.items.length == loadedCount) break;
    }
    return list;
  }

  /// 발견 카드의 상대 사진 주소는 매칭 상세에서 온다. 그 조회가 실패해 비어 있는
  /// 카드는 목록을 다시 받을 때 함께 다시 받는다.
  void _reloadFailedMatches(List<MomentSummary> items) {
    for (final item in items) {
      if (item.matchId case final matchId?) {
        final provider = matchDetailViewModelProvider(matchId);
        if (ref.exists(provider) && ref.read(provider).hasError) {
          ref.invalidate(provider);
        }
      }
    }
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
