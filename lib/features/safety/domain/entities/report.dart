enum ReportTargetType {
  photo('PHOTO', '사진'),
  postcard('POSTCARD', '엽서'),
  user('USER', '사용자');

  const ReportTargetType(this.apiValue, this.label);

  final String apiValue;
  final String label;
}

final class Report {
  const Report({
    required this.id,
    required this.targetType,
    required this.targetId,
    required this.reasonCode,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String targetType;
  final String targetId;
  final String reasonCode;
  final String status;
  final DateTime createdAt;
}
