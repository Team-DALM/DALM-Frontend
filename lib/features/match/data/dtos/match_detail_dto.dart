import 'package:dalm/l10n/l10n.dart';

final class MatchDetailDto {
  const MatchDetailDto({
    required this.matchId,
    required this.myPhoto,
    required this.partnerPhoto,
    required this.partner,
    this.explanation,
    this.similarityScores = const {},
    this.matchedAt,
    this.postcardPermission,
    this.partnerLanguage,
  });

  final String? explanation;
  final String? partnerLanguage;
  final Map<String, double> similarityScores;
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
    final scores = json['similarity_scores'];

    if (myPhoto is! Map || partnerPhoto is! Map) {
      throw FormatException(DalmL10n.current.matchPhotoInfoInvalid);
    }

    return MatchDetailDto(
      matchId: json['id'] as String,
      explanation: json['explanation'] as String?,
      similarityScores: scores is Map
          ? {
              for (final MapEntry(:key, :value) in scores.entries)
                if (key is String && value is num && value >= 0 && value <= 1)
                  key: value.toDouble(),
            }
          : const {},
      matchedAt: DateTime.tryParse(json['matched_at'] as String? ?? ''),
      postcardPermission: json['postcard_permission'] as String?,
      partnerLanguage: json['partner_language'] as String?,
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
