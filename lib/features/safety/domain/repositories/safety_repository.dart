import '../entities/report.dart';

abstract interface class SafetyRepository {
  Future<Report> reportPhoto({
    required String photoId,
    required String reasonCode,
    String? detail,
  });
}
