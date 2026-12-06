import '../../domain/entities/match_detail.dart';
import '../dtos/match_detail_dto.dart';

final class MatchMapper {
  const MatchMapper._();

  static MatchDetail toDetailEntity(MatchDetailDto dto) {
    return MatchDetail(
      id: dto.id,
      myPhotoId: dto.myPhoto.id,
      myImageUrl: dto.myPhoto.imageUrl,
      partnerImageUrl: dto.partnerPhoto.imageUrl,
      explanation: dto.explanation,
      matchedAt: dto.matchedAt,
      postcardPermission: switch (dto.postcardPermission) {
        'CAN_SEND' => PostcardPermission.canSend,
        'WAITING_FOR_FIRST' => PostcardPermission.waitingForFirst,
        'WAITING_FOR_REPLY' => PostcardPermission.waitingForReply,
        'BLOCKED' => PostcardPermission.blocked,
        _ => throw FormatException(
          '지원하지 않는 엽서 발송 상태입니다: ${dto.postcardPermission}',
        ),
      },
    );
  }
}
