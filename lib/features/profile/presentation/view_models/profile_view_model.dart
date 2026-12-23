import 'package:dalm/core/storage/token_storage_provider.dart';
import 'package:dalm/features/profile/data/providers/profile_data_providers.dart';
import 'package:dalm/features/profile/domain/entities/profile_overview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final profileViewModelProvider =
    AsyncNotifierProvider.autoDispose<ProfileViewModel, ProfileOverview>(
      ProfileViewModel.new,
    );

final class ProfileViewModel extends AsyncNotifier<ProfileOverview> {
  @override
  Future<ProfileOverview> build() async {
    final repository = ref.watch(profileRepositoryProvider);

    // 앱으로 돌아와 다시 불러오다 실패해도 보던 기록 수를 지우지 않는다.
    // 계정이 바뀌었을 때는 AsyncLoading이라 앞 계정의 값을 이어 쓰지 않는다.
    final shown = state.asData?.value;
    try {
      return await keepForAccount(ref, repository.getMyProfile);
    } on Object {
      if (shown == null) rethrow;
      return shown;
    }
  }

  /// 받지 못했으면 false. 그사이 로그인이 끝났으면 알릴 일이 아니라 true.
  Future<bool> refresh() async {
    final session = ref.read(accountSessionProvider);
    final result = await AsyncValue.guard(
      () => ref.read(profileRepositoryProvider).getMyProfile(),
    );
    if (!ref.mounted || ref.read(accountSessionProvider) != session) {
      return true;
    }
    if (result is AsyncData || state is! AsyncData) state = result;
    return result is AsyncData;
  }
}
