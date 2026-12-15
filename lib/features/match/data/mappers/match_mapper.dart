import 'package:dalm/l10n/l10n.dart';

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
      partnerLanguage: dto.partnerLanguage,
      postcardPermission: switch (dto.postcardPermission) {
        'CAN_SEND' => PostcardPermission.canSend,
        'WAITING_FOR_FIRST' => PostcardPermission.waitingForFirst,
        'WAITING_FOR_REPLY' => PostcardPermission.waitingForReply,
        'BLOCKED' || null => PostcardPermission.blocked,
        final String value => throw FormatException(
          DalmL10n.current.matchUnsupportedPostcardPermission(value),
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
