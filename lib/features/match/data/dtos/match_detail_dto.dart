/// GET /v1/matches/{match_id}의 상세 응답.
final class MatchDetailDto {
  const MatchDetailDto({
    required this.id,
    required this.myPhoto,
    required this.partnerPhoto,
    required this.explanation,
    required this.matchedAt,
    required this.postcardPermission,
  });

  final String id;
  final MatchedPhotoDto myPhoto;
  final MatchedPhotoDto partnerPhoto;
  final String explanation;
  final DateTime matchedAt;
  final String postcardPermission;

  factory MatchDetailDto.fromJson(Map<String, dynamic> json) {
    return MatchDetailDto(
      id: json['id'] as String,
      myPhoto: MatchedPhotoDto.fromJson(
        Map<String, dynamic>.from(json['my_photo'] as Map),
      ),
      partnerPhoto: MatchedPhotoDto.fromJson(
        Map<String, dynamic>.from(json['partner_photo'] as Map),
      ),
      explanation: json['explanation'] as String,
      matchedAt: DateTime.parse(json['matched_at'] as String),
      postcardPermission: json['postcard_permission'] as String,
    );
  }
}

final class MatchedPhotoDto {
  const MatchedPhotoDto({required this.id, required this.imageUrl});

  final String id;
  final String imageUrl;

  factory MatchedPhotoDto.fromJson(Map<String, dynamic> json) {
    return MatchedPhotoDto(
      id: json['id'] as String,
      imageUrl: json['image_url'] as String,
    );
  }
}
