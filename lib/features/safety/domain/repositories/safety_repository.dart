import '../entities/report.dart';

abstract interface class SafetyRepository {
  Future<void> blockUser(String userId);

  Future<Report> report({
    required ReportTargetType targetType,
    required String targetId,
    required String reasonCode,
    String? detail,
  });
}
