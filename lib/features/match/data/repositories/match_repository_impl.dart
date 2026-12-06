import '../../domain/entities/match_detail.dart';
import '../../domain/repositories/match_repository.dart';
import '../datasources/match_remote_data_source.dart';
import '../mappers/match_mapper.dart';

final class MatchRepositoryImpl implements MatchRepository {
  MatchRepositoryImpl(this._remoteDataSource);

  final MatchRemoteDataSource _remoteDataSource;

  @override
  Future<MatchDetail> getMatchDetail(String matchId) async {
    return MatchMapper.toDetailEntity(
      await _remoteDataSource.getMatchDetail(matchId),
    );
  }
}
