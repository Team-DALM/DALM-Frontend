final class MonthlyMomentSummaryDto {
  const MonthlyMomentSummaryDto({
    required this.month,
    required this.photoCount,
    required this.analyzedPhotoCount,
    required this.registrationHours,
    required this.featureCounts,
  });

  final String month;
  final int photoCount;
  final int analyzedPhotoCount;
  final Map<int, int> registrationHours;
  final Map<String, Map<String, int>> featureCounts;

  factory MonthlyMomentSummaryDto.fromJson(Map<String, dynamic> json) {
    final hours = Map<String, dynamic>.from(
      json['registration_hours'] as Map? ?? const {},
    );
    final features = Map<String, dynamic>.from(
      json['feature_counts'] as Map? ?? const {},
    );

    return MonthlyMomentSummaryDto(
      month: json['month'] as String,
      photoCount: json['photo_count'] as int,
      analyzedPhotoCount: json['analyzed_photo_count'] as int,
      registrationHours: {
        for (final entry in hours.entries)
          if (int.tryParse(entry.key) case final hour?)
            hour: entry.value as int,
      },
      featureCounts: {
        for (final category in features.entries)
          category.key: Map<String, dynamic>.from(category.value as Map)
              .map((key, value) => MapEntry(key, value as int)),
      },
    );
  }
}
