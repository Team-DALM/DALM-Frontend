import '../entities/report.dart';

abstract interface class SafetyRepository {
  Future<void> blockUser(String userId);

  Future<Report> reportPhoto({
    required String photoId,
    required String reasonCode,
    String? detail,
  });
}
