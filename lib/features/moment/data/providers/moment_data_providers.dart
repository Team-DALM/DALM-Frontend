import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../../../core/storage/token_storage_provider.dart';
import '../../domain/repositories/moment_repository.dart';
import '../../domain/entities/moment_page.dart';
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

final currentMonthMomentsProvider = FutureProvider.autoDispose(
  (ref) => keepForAccount(ref, () async {
    final dto = await ref
        .watch(momentRemoteDataSourceProvider)
        .getMoments(status: 'ALL', size: 50, month: 'current');
    return MomentMapper.toPageEntity(dto);
  }),
);

final currentMonthMomentSummaryProvider =
    FutureProvider.autoDispose<MonthlyMomentSummary>(
      (ref) => keepForAccount(ref, () async {
        final dto = await ref
            .watch(momentRemoteDataSourceProvider)
            .getMonthlySummary();
        return MonthlyMomentSummary(
          month: dto.month,
          photoCount: dto.photoCount,
          analyzedPhotoCount: dto.analyzedPhotoCount,
          registrationHours: dto.registrationHours,
          featureCounts: dto.featureCounts,
          featureLabels: dto.featureLabels,
        );
      }),
    );

/// 지난 달('YYYY-MM') 한 달의 기록. 나 탭의 달 카드 배경과 기록 달력에 쓴다.
final monthMomentsProvider = FutureProvider.autoDispose
    .family<MomentPage, String>(
      (ref, month) => keepForAccount(ref, () async {
        final dto = await ref
            .watch(momentRemoteDataSourceProvider)
            .getMoments(status: 'ALL', size: 50, month: month);
        return MomentMapper.toPageEntity(dto);
      }),
    );

/// 지난 달('YYYY-MM') 한 달의 시선 요약.
final monthMomentSummaryProvider = FutureProvider.autoDispose
    .family<MonthlyMomentSummary, String>(
      (ref, month) => keepForAccount(ref, () async {
        final dto = await ref
            .watch(momentRemoteDataSourceProvider)
            .getMonthlySummary(month: month);
        return MonthlyMomentSummary(
          month: dto.month,
          photoCount: dto.photoCount,
          analyzedPhotoCount: dto.analyzedPhotoCount,
          registrationHours: dto.registrationHours,
          featureCounts: dto.featureCounts,
          featureLabels: dto.featureLabels,
        );
      }),
    );
