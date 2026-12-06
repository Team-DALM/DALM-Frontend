final class ReportDto {
  const ReportDto({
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

  factory ReportDto.fromJson(Map<String, dynamic> json) {
    return ReportDto(
      id: json['id'] as String,
      targetType: json['target_type'] as String,
      targetId: json['target_id'] as String,
      reasonCode: json['reason_code'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
