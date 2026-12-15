enum PostcardPermission { canSend, waitingForFirst, waitingForReply, blocked }

final class MatchDetail {
  const MatchDetail({
    required this.matchId,
    required this.myPhoto,
    required this.partnerPhoto,
    required this.partner,
    this.explanation = '',
    this.similarityScores = const {},
    this.matchedAt,
    this.postcardPermission = PostcardPermission.blocked,
    this.partnerLanguage,
  });

  final String explanation;

  /// 상대가 최근에 쓴 기기의 언어(`ko`·`en`·`ja`). 보낸 엽서가 이 언어로 번역돼 전해진다.
  final String? partnerLanguage;
  final Map<String, double> similarityScores;
  final DateTime? matchedAt;
  String get id => matchId;
  String get myPhotoId => myPhoto.id;
  final PostcardPermission postcardPermission;

  MatchDetail.preview({
    required String id,
    required String myPhotoId,
    required String myImageUrl,
    required String partnerImageUrl,
    required DateTime matchedAt,
    required String explanation,
    Map<String, double> similarityScores = const {},
    required PostcardPermission postcardPermission,
    String? partnerLanguage,
  }) : this(
         matchId: id,
         myPhoto: MatchPhoto(
           id: myPhotoId,
           imageUrl: myImageUrl,
           registeredAt: matchedAt,
           deleted: false,
         ),
         partnerPhoto: MatchPhoto(
           id: '',
           imageUrl: partnerImageUrl,
           registeredAt: matchedAt,
           deleted: false,
         ),
         partner: null,
         matchedAt: matchedAt,
         explanation: explanation,
         similarityScores: similarityScores,
         postcardPermission: postcardPermission,
         partnerLanguage: partnerLanguage,
       );

  final String matchId;
  final MatchPhoto myPhoto;
  final MatchPhoto partnerPhoto;
  final MatchPartner? partner;

  String get myImageUrl => myPhoto.imageUrl;
  String get partnerImageUrl => partnerPhoto.imageUrl;
}

final class MatchPhoto {
  const MatchPhoto({
    required this.id,
    required this.imageUrl,
    required this.registeredAt,
    required this.deleted,
  });

  final String id;
  final String imageUrl;
  final DateTime registeredAt;
  final bool deleted;
}

final class MatchPartner {
  const MatchPartner({
    required this.id,
    required this.nickname,
    required this.profileImageUrl,
  });

  final String id;
  final String nickname;
  final String? profileImageUrl;
}
