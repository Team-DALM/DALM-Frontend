import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../domain/repositories/match_repository.dart';
import '../datasources/match_remote_data_source.dart';
import '../repositories/match_repository_impl.dart';

final matchRemoteDataSourceProvider = Provider<MatchRemoteDataSource>((ref) {
  return DioMatchRemoteDataSource(ref.watch(dioProvider));
});

final matchRepositoryProvider = Provider<MatchRepository>((ref) {
  return MatchRepositoryImpl(ref.watch(matchRemoteDataSourceProvider));
});
