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
      myPhoto: MatchPhoto(
        id: dto.myPhoto.id,
        imageUrl: dto.myPhoto.imageUrl,
        registeredAt: dto.myPhoto.registeredAt,
        deleted: dto.myPhoto.deleted,
      ),
      partnerPhoto: MatchPhoto(
        id: dto.partnerPhoto.id,
        imageUrl: dto.partnerPhoto.imageUrl,
        registeredAt: dto.partnerPhoto.registeredAt,
        deleted: dto.partnerPhoto.deleted,
      ),
      partner: dto.partner == null
          ? null
          : MatchPartner(
              id: dto.partner!.id,
              nickname: dto.partner!.nickname,
              profileImageUrl: dto.partner!.profileImageUrl,
            ),
    );
  }
}
