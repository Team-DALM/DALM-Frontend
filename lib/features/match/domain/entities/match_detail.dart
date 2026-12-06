enum PostcardPermission { canSend, waitingForFirst, waitingForReply, blocked }

final class MatchDetail {
  const MatchDetail({
    required this.id,
    required this.myPhotoId,
    required this.myImageUrl,
    required this.partnerImageUrl,
    required this.explanation,
    required this.matchedAt,
    required this.postcardPermission,
  });

  final String id;
  final String myPhotoId;
  final String myImageUrl;
  final String partnerImageUrl;
  final String explanation;
  final DateTime matchedAt;

  /// 서버가 판정한 현재 발송 권한. 최초 발송과 이후 답장에 모두 적용된다.
  final PostcardPermission postcardPermission;
}
