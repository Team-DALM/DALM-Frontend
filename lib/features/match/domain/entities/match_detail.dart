final class MatchDetail {
  const MatchDetail({
    required this.matchId,
    required this.myPhoto,
    required this.partnerPhoto,
    required this.partner,
  });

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
