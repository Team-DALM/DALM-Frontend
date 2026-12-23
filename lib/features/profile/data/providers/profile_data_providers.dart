import 'package:dalm/core/network/dio_provider.dart';
import 'package:dalm/core/storage/token_storage_provider.dart';
import 'package:dalm/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:dalm/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:dalm/features/profile/domain/entities/profile_login_provider.dart';
import 'package:dalm/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final profileRemoteDataSourceProvider = Provider<ProfileRemoteDataSource>((
  ref,
) {
  return DioProfileRemoteDataSource(ref.watch(dioProvider));
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepositoryImpl(ref.watch(profileRemoteDataSourceProvider));
});

final profileLoginProviderProvider =
    FutureProvider.autoDispose<ProfileLoginProvider>((ref) async {
      ref.watch(accountSessionProvider);
      final provider = await ref
          .watch(profileRemoteDataSourceProvider)
          .getMyLoginProvider();
      // 받지 못했으면 들고 있지 않고, 화면을 다시 열 때 다시 받는다.
      if (ref.mounted) ref.keepAlive();

      return switch (provider.toUpperCase()) {
        'APPLE' => ProfileLoginProvider.apple,
        _ => ProfileLoginProvider.kakao,
      };
    });
