import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../domain/repositories/moment_repository.dart';
import '../../domain/entities/monthly_moment_summary.dart';
import '../mappers/moment_mapper.dart';
import '../../domain/repositories/moment_management_repository.dart';
import '../repositories/moment_management_repository_impl.dart';
import '../datasources/moment_remote_data_source.dart';
import '../repositories/moment_repository_impl.dart';

/// Dio를 사용하는 MomentRemotDataSource를 제공한다.
final momentRemoteDataSourceProvider = Provider<MomentRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);

  return DioMomentRemoteDataSource(dio);
});

/// 화면과 ViewModel에서 사용할 MomentRepositroy를 제공한다.
final momentRepositoryProvider = Provider<MomentRepository>((ref) {
  final remoteDataSource = ref.watch(momentRemoteDataSourceProvider);

  return MomentRepositoryImpl(remoteDataSource);
});

final momentManagementRepositoryProvider = Provider<MomentManagementRepository>(
  (ref) {
    return MomentManagementRepositoryImpl(ref.watch(dioProvider));
  },
);

final currentMonthMomentsProvider = FutureProvider((ref) async {
  final dto = await ref
      .watch(momentRemoteDataSourceProvider)
      .getMoments(status: 'ALL', size: 50, month: 'current');
  return MomentMapper.toPageEntity(dto);
});

final currentMonthMomentSummaryProvider = FutureProvider<MonthlyMomentSummary>((
  ref,
) async {
  final dto = await ref
      .watch(momentRemoteDataSourceProvider)
      .getMonthlySummary();
  return MonthlyMomentSummary(
    month: dto.month,
    photoCount: dto.photoCount,
    analyzedPhotoCount: dto.analyzedPhotoCount,
    registrationHours: dto.registrationHours,
    featureCounts: dto.featureCounts,
  );
});
