final class MatchDetailDto {
  const MatchDetailDto({
    required this.matchId,
    required this.myPhoto,
    required this.partnerPhoto,
    required this.partner,
    this.explanation,
    this.matchedAt,
    this.postcardPermission,
  });

  final String? explanation;
  final DateTime? matchedAt;
  final String? postcardPermission;
  final String matchId;
  final MatchPhotoDto myPhoto;
  final MatchPhotoDto partnerPhoto;
  final MatchPartnerDto? partner;

  String get myImageUrl => myPhoto.imageUrl;
  String get partnerImageUrl => partnerPhoto.imageUrl;

  factory MatchDetailDto.fromJson(Map<String, dynamic> json) {
    final myPhoto = json['my_photo'];
    final partnerPhoto = json['partner_photo'];
    final partner = json['partner'];

    if (myPhoto is! Map || partnerPhoto is! Map) {
      throw const FormatException('매칭 사진 정보가 올바르지 않습니다.');
    }

    return MatchDetailDto(
      matchId: json['id'] as String,
      explanation: json['explanation'] as String?,
      matchedAt: DateTime.tryParse(json['matched_at'] as String? ?? ''),
      postcardPermission: json['postcard_permission'] as String?,
      myPhoto: MatchPhotoDto.fromJson(Map<String, dynamic>.from(myPhoto)),
      partnerPhoto: MatchPhotoDto.fromJson(
        Map<String, dynamic>.from(partnerPhoto),
      ),
      partner: partner is Map
          ? MatchPartnerDto.fromJson(Map<String, dynamic>.from(partner))
          : null,
    );
  }
}

final class MatchPhotoDto {
  const MatchPhotoDto({
    required this.id,
    required this.imageUrl,
    required this.registeredAt,
    required this.deleted,
  });

  final String id;
  final String imageUrl;
  final DateTime registeredAt;
  final bool deleted;

  factory MatchPhotoDto.fromJson(Map<String, dynamic> json) {
    return MatchPhotoDto(
      id: json['id'] as String,
      imageUrl: json['image_url'] as String,
      registeredAt: DateTime.parse(json['registered_at'] as String),
      deleted: json['deleted'] as bool? ?? false,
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
