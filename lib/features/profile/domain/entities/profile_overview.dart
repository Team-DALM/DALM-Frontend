final class ProfileOverview {
  const ProfileOverview({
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
  final ProfileVision? vision;
}

final class ProfileVision {
  const ProfileVision({
    required this.month,
    required this.summary,
    required this.keywords,
    required this.metrics,
  });

  final String month;
  final String summary;
  final List<String> keywords;
  final List<ProfileVisionMetric> metrics;
}

final class ProfileVisionMetric {
  const ProfileVisionMetric({required this.label, required this.value});

  final String label;
  final int value;
}
