enum ReportTargetType {
  photo('PHOTO'),
  postcard('POSTCARD'),
  user('USER');

  const ReportTargetType(this.apiValue);

  final String apiValue;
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
