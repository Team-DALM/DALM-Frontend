final class MonthlyMomentSummary {
  const MonthlyMomentSummary({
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

  /// 태그의 화면 언어 표시 이름(`{갈래: {한국어 태그: 표시 이름}}`).
  final Map<String, Map<String, String>> featureLabels;

  List<MonthlyFeatureCount> get topFeatures {
    final features = <MonthlyFeatureCount>[
      for (final category in featureCounts.entries)
        for (final feature in category.value.entries)
          MonthlyFeatureCount(
            category: category.key,
            tag: feature.key,
            // 표시 이름이 없으면(옛 서버, 번역 없음) 한국어 태그를 그대로 쓴다.
            label: featureLabels[category.key]?[feature.key] ?? feature.key,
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
    required this.tag,
    required this.label,
    required this.count,
  });

  /// 갈래: `scene`, `objects`, `mood`.
  final String category;

  /// 서버의 한국어 태그. 언어와 상관없이 같다.
  final String tag;

  /// 화면에 보여 줄 이름.
  final String label;
  final int count;
}
