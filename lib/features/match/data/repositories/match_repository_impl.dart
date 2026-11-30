import '../../domain/entities/match_detail.dart';
import '../../domain/repositories/match_repository.dart';
import '../datasources/match_remote_data_source.dart';

final class MatchRepositoryImpl implements MatchRepository {
  const MatchRepositoryImpl(this._remoteDataSource);

  final MatchRemoteDataSource _remoteDataSource;

  @override
  Future<MatchDetail> getMatchDetail(String matchId) async {
    final dto = await _remoteDataSource.getMatchDetail(matchId);

    return MatchDetail(
      matchId: dto.matchId,
      myImageUrl: dto.myImageUrl,
      partnerImageUrl: dto.partnerImageUrl,
      partner: MatchPartner(
        id: dto.partner.id,
        nickname: dto.partner.nickname,
        profileImageUrl: dto.partner.profileImageUrl,
      ),
    );
  }
}
