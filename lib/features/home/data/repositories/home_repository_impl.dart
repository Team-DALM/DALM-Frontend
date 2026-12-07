import '../../domain/entities/home_overview.dart';
import '../../domain/repositories/home_repository.dart';
import '../datasources/home_remote_data_source.dart';
import '../mappers/home_mapper.dart';

final class HomeRepositoryImpl implements HomeRepository {
  HomeRepositoryImpl(this._remoteDataSource);

  final HomeRemoteDataSource _remoteDataSource;

  @override
  Future<HomeOverview> getHomeOverview() async {
    final failed = <HomeSection>{};
    Future<T?> load<T>(
      HomeSection section,
      Future<T> Function() request,
    ) async {
      try {
        return await request();
      } on Object {
        failed.add(section);
        return null;
      }
    }

    final todayRequest = load(HomeSection.today, () async {
      final data = await _remoteDataSource.getToday();
      return (
        canRegister: data.canRegister,
        photo: HomeMapper.toTodayPhotoEntity(data.photo),
      );
    });
    final searchingRequest = load(HomeSection.searching, () async {
      final data = await _remoteDataSource.getSearchingMoments();
      return data.items
          .map(HomeMapper.toSearchingMomentEntity)
          .toList(growable: false);
    });
    final recentMatchRequest = load(HomeSection.recentMatch, () async {
      return HomeMapper.toRecentMatchOverview(
        await _remoteDataSource.getRecentMatch(),
      );
    });

    final today = await todayRequest;
    final searching = await searchingRequest;
    final recent = await recentMatchRequest;
    return HomeOverview(
      canRegister: today?.canRegister ?? false,
      todayPhoto: today?.photo,
      searchingMoments: searching ?? const [],
      recentMatch: recent?.recentMatch,
      unviewedMatchCount: recent?.unviewedMatchCount ?? 0,
      failedSections: Set.unmodifiable(failed),
    );
  }
}
