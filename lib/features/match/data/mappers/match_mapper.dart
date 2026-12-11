import '../../domain/entities/match_detail.dart';
import '../dtos/match_detail_dto.dart';

final class MatchMapper {
  const MatchMapper._();

  static MatchDetail toDetailEntity(MatchDetailDto dto) {
    return MatchDetail(
      matchId: dto.matchId,
      myPhoto: _photo(dto.myPhoto),
      partnerPhoto: _photo(dto.partnerPhoto),
      partner: switch (dto.partner) {
        final partner? => MatchPartner(
          id: partner.id,
          nickname: partner.nickname,
          profileImageUrl: partner.profileImageUrl,
        ),
        null => null,
      },
      explanation: dto.explanation ?? '',
      similarityScores: dto.similarityScores,
      matchedAt: dto.matchedAt,
      postcardPermission: switch (dto.postcardPermission) {
        'CAN_SEND' => PostcardPermission.canSend,
        'WAITING_FOR_FIRST' => PostcardPermission.waitingForFirst,
        'WAITING_FOR_REPLY' => PostcardPermission.waitingForReply,
        'BLOCKED' || null => PostcardPermission.blocked,
        _ => throw FormatException(
          '지원하지 않는 엽서 발송 상태입니다: ${dto.postcardPermission}',
        ),
      },
    );
  }

  static MatchPhoto _photo(MatchPhotoDto dto) => MatchPhoto(
    id: dto.id,
    imageUrl: dto.imageUrl,
    registeredAt: dto.registeredAt,
    deleted: dto.deleted,
  );
}
