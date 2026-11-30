final class MatchDetailDto {
  const MatchDetailDto({
    required this.matchId,
    required this.myImageUrl,
    required this.partnerImageUrl,
    required this.partner,
  });

  final String matchId;
  final String myImageUrl;
  final String partnerImageUrl;
  final MatchPartnerDto partner;

  factory MatchDetailDto.fromJson(Map<String, dynamic> json) {
    final partner = json['partner'];

    if (partner is! Map) {
      throw const FormatException('매칭 상대 정보가 올바르지 않습니다.');
    }

    return MatchDetailDto(
      matchId: json['match_id'] as String,
      myImageUrl: json['my_image_url'] as String,
      partnerImageUrl: json['partner_image_url'] as String,
      partner: MatchPartnerDto.fromJson(Map<String, dynamic>.from(partner)),
    );
  }
}

final class MatchPartnerDto {
  const MatchPartnerDto({
    required this.id,
    required this.nickname,
    required this.profileImageUrl,
  });

  final String id;
  final String nickname;
  final String? profileImageUrl;

  factory MatchPartnerDto.fromJson(Map<String, dynamic> json) {
    return MatchPartnerDto(
      id: json['id'] as String,
      nickname: json['nickname'] as String,
      profileImageUrl: json['profile_image_url'] as String?,
    );
  }
}
