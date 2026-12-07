import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/home_data_providers.dart';
import '../../domain/entities/home_overview.dart';

final homeViewModelProvider =
    AsyncNotifierProvider<HomeViewModel, HomeOverview>(HomeViewModel.new);

final class HomeViewModel extends AsyncNotifier<HomeOverview> {
  var _refreshing = false;

  @override
  Future<HomeOverview> build() {
    final repository = ref.watch(homeRepositoryProvider);

    return repository.getHomeOverview();
  }

  Future<void> refresh() async {
    if (state.isLoading || _refreshing) return;
    _refreshing = true;
    try {
      final repository = ref.read(homeRepositoryProvider);
      final result = await AsyncValue.guard(repository.getHomeOverview);
      if (ref.mounted &&
          identical(repository, ref.read(homeRepositoryProvider))) {
        state = result;
      }
    } finally {
      _refreshing = false;
    }
  }
}
