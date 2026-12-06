import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../domain/repositories/safety_repository.dart';
import '../datasources/safety_remote_data_source.dart';
import '../repositories/safety_repository_impl.dart';

final safetyRemoteDataSourceProvider = Provider<SafetyRemoteDataSource>((ref) {
  return DioSafetyRemoteDataSource(ref.watch(dioProvider));
});

final safetyRepositoryProvider = Provider<SafetyRepository>((ref) {
  return SafetyRepositoryImpl(ref.watch(safetyRemoteDataSourceProvider));
});
