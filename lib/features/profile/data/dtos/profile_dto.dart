import 'package:dalm/l10n/l10n.dart';

final class ProfileDto {
  const ProfileDto({
    required this.id,
    required this.nickname,
    required this.createdAt,
    required this.photoCount,
    required this.matchCount,
    required this.receivedPostcardCount,
    this.vision,
  });

  final String id;
  final String nickname;
  final DateTime createdAt;
  final int photoCount;
  final int matchCount;
  final int receivedPostcardCount;
  final ProfileVisionDto? vision;

  factory ProfileDto.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'];

    if (stats is! Map) {
      throw FormatException(DalmL10n.current.profileErrorInvalidStats);
    }

    return ProfileDto(
      id: json['id'] as String,
      nickname: json['nickname'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      photoCount: stats['photo_count'] as int,
      matchCount: stats['match_count'] as int,
      receivedPostcardCount: (stats['received_postcard_count'] as int?) ?? 0,
      vision: json['vision'] == null
          ? null
          : ProfileVisionDto.fromJson(
              Map<String, dynamic>.from(json['vision'] as Map),
            ),
    );
  }
}

final class ProfileVisionDto {
  const ProfileVisionDto({
    required this.month,
    required this.summary,
    required this.keywords,
    required this.metrics,
  });

  final String month;
  final String summary;
  final List<String> keywords;
  final List<ProfileVisionMetricDto> metrics;

  factory ProfileVisionDto.fromJson(Map<String, dynamic> json) {
    return ProfileVisionDto(
      month: json['month'] as String,
      summary: json['summary'] as String,
      keywords: (json['keywords'] as List<dynamic>)
          .map((keyword) => keyword as String)
          .toList(growable: false),
      metrics: (json['metrics'] as List<dynamic>)
          .map(
            (metric) => ProfileVisionMetricDto.fromJson(
              Map<String, dynamic>.from(metric as Map),
            ),
          )
          .toList(growable: false),
    );
  }
}

final class ProfileVisionMetricDto {
  const ProfileVisionMetricDto({required this.label, required this.value});

  final String label;
  final int value;

  factory ProfileVisionMetricDto.fromJson(Map<String, dynamic> json) {
    return ProfileVisionMetricDto(
      label: json['label'] as String,
      value: json['value'] as int,
    );
  }
}
