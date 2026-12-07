final class MonthlyMomentSummary {
  const MonthlyMomentSummary({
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

  List<MonthlyFeatureCount> get topFeatures {
    final features = <MonthlyFeatureCount>[
      for (final category in featureCounts.entries)
        for (final feature in category.value.entries)
          MonthlyFeatureCount(
            category: category.key,
            label: feature.key,
            count: feature.value,
          ),
    ]..sort((a, b) => b.count.compareTo(a.count));
    return List.unmodifiable(features);
  }

  int? get mostFrequentHour {
    if (registrationHours.isEmpty) return null;
    return registrationHours.entries
        .reduce((a, b) => a.value >= b.value ? a : b)
        .key;
  }
}

final class MonthlyFeatureCount {
  const MonthlyFeatureCount({
    required this.category,
    required this.label,
    required this.count,
  });

  final String category;
  final String label;
  final int count;
}
