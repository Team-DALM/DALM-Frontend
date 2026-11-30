final class MatchDetailDto {
  const MatchDetailDto({
    required this.matchId,
    required this.myImageUrl,
    required this.partnerImageUrl,
  });

  final String matchId;
  final String myImageUrl;
  final String partnerImageUrl;

  factory MatchDetailDto.fromJson(Map<String, dynamic> json) {
    return MatchDetailDto(
      matchId: json['match_id'] as String,
      myImageUrl: json['my_image_url'] as String,
      partnerImageUrl: json['partner_image_url'] as String,
    );
  }
}
