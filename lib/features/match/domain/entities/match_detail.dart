final class MatchDetail {
  const MatchDetail({
    required this.matchId,
    required this.myImageUrl,
    required this.partnerImageUrl,
    required this.partner,
  });

  final String matchId;
  final String myImageUrl;
  final String partnerImageUrl;
  final MatchPartner partner;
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
