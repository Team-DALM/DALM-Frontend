final class MonthlyMomentSummaryDto {
  const MonthlyMomentSummaryDto({
    required this.month,
    required this.photoCount,
    required this.analyzedPhotoCount,
    required this.registrationHours,
    required this.featureCounts,
    this.featureLabels = const {},
  });

  final String month;
  final int photoCount;
  final int analyzedPhotoCount;
  final Map<int, int> registrationHours;
  final Map<String, Map<String, int>> featureCounts;

  /// `feature_counts`와 같은 `{갈래: {한국어 태그: 표시 이름}}`.
  /// 표시 이름은 요청 언어로 온다. 옛 서버에는 없다.
  final Map<String, Map<String, String>> featureLabels;

  factory MonthlyMomentSummaryDto.fromJson(Map<String, dynamic> json) {
    final hours = Map<String, dynamic>.from(
      json['registration_hours'] as Map? ?? const {},
    );
    final features = Map<String, dynamic>.from(
      json['feature_counts'] as Map? ?? const {},
    );

    final labels = Map<String, dynamic>.from(
      json['feature_labels'] as Map? ?? const {},
    );

    return MonthlyMomentSummaryDto(
      month: json['month'] as String,
      photoCount: json['photo_count'] as int,
      analyzedPhotoCount: json['analyzed_photo_count'] as int,
      registrationHours: {
        for (final entry in hours.entries)
          ?int.tryParse(entry.key): entry.value as int,
      },
      featureCounts: {
        for (final category in features.entries)
          category.key: Map<String, dynamic>.from(category.value as Map)
              .map((key, value) => MapEntry(key, value as int)),
      },
      featureLabels: {
        for (final category in labels.entries)
          if (category.value is Map)
            category.key: {
              for (final label in (category.value as Map).entries)
                if (label.value case final String name
                    when name.trim().isNotEmpty)
                  label.key as String: name,
            },
      },
    );
  }
}
