import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/home_data_providers.dart';
import '../../domain/entities/home_overview.dart';

final homeViewModelProvider =
    AsyncNotifierProvider<HomeViewModel, HomeOverview>(HomeViewModel.new);

final class HomeViewModel extends AsyncNotifier<HomeOverview> {
  Future<bool>? _refreshing;
  int _generation = 0;

  @override
  Future<HomeOverview> build() {
    _generation++;
    _refreshing = null;
    final repository = ref.watch(homeRepositoryProvider);

    return repository.getHomeOverview();
  }

  /// 보여 주던 내용을 둔 채 다시 받는다. 받지 못한 구역이 있으면 false.
  ///
  /// 받지 못한 구역은 마지막으로 받은 내용을 그대로 보여 준다. 계정이 바뀌면
  /// [build]부터 새로 시작하므로 앞 사람의 내용이 이어지지 않는다.
  Future<bool> refresh() async {
    if (state.isLoading) return true;
    // 화면에 돌아와 이미 다시 받는 중에 당겼으면 그 결과를 함께 기다린다.
    if (_refreshing case final running?) return running;
    late final Future<bool> started;
    started = _reload().whenComplete(() {
      if (identical(_refreshing, started)) _refreshing = null;
    });
    return _refreshing = started;
  }

  /// 서버 내용이 방금 바뀌었을 때. 바뀌기 전에 떠난 요청은 끝까지 기다렸다가 다시 받는다.
  Future<void> refreshAfterChange() async {
    if (state.isLoading) {
      ref.invalidateSelf();
      return;
    }
    await _refreshing;
    if (ref.mounted) await refresh();
  }

  Future<bool> _reload() async {
    final generation = _generation;
    final repository = ref.read(homeRepositoryProvider);
    final result = await AsyncValue.guard(repository.getHomeOverview);
    if (!ref.mounted ||
        generation != _generation ||
        !identical(repository, ref.read(homeRepositoryProvider))) {
      return true;
    }
    // 오류에 딸린 값은 계정이 바뀌기 전의 것일 수 있어 이어 쓰지 않는다.
    final previous = state.hasError ? null : state.value;
    final loaded = result.value;
    if (loaded == null) {
      if (previous == null) state = result;
      return false;
    }
    state = AsyncData(
      previous == null ? loaded : loaded.keepingLoadedFrom(previous),
    );
    return loaded.failedSections.isEmpty;
  }
}
