import 'package:dalm/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:dalm/features/profile/domain/entities/profile_overview.dart';
import 'package:dalm/features/profile/domain/repositories/profile_repository.dart';

final class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._remoteDataSource);

  final ProfileRemoteDataSource _remoteDataSource;

  @override
  Future<ProfileOverview> getMyProfile() async {
    final dto = await _remoteDataSource.getMyProfile();

    return ProfileOverview(
      id: dto.id,
      nickname: dto.nickname,
      createdAt: dto.createdAt,
      photoCount: dto.photoCount,
      matchCount: dto.matchCount,
      receivedPostcardCount: dto.receivedPostcardCount,
      vision: dto.vision == null
          ? null
          : ProfileVision(
              month: dto.vision!.month,
              summary: dto.vision!.summary,
              keywords: dto.vision!.keywords,
              metrics: dto.vision!.metrics
                  .map(
                    (metric) => ProfileVisionMetric(
                      label: metric.label,
                      value: metric.value,
                    ),
                  )
                  .toList(growable: false),
            ),
    );
  }

  @override
  Future<void> withdrawMyAccount() {
    return _remoteDataSource.withdrawMyAccount();
  }
}
