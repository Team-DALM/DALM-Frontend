import '../../domain/entities/report.dart';
import '../../domain/repositories/safety_repository.dart';
import '../datasources/safety_remote_data_source.dart';

final class SafetyRepositoryImpl implements SafetyRepository {
  const SafetyRepositoryImpl(this._remoteDataSource);

  final SafetyRemoteDataSource _remoteDataSource;

  @override
  Future<void> blockUser(String userId) {
    return _remoteDataSource.blockUser(userId);
  }

  @override
  Future<Report> report({
    required ReportTargetType targetType,
    required String targetId,
    required String reasonCode,
    String? detail,
  }) async {
    final dto = await _remoteDataSource.report(
      targetType: targetType,
      targetId: targetId,
      reasonCode: reasonCode,
      detail: detail,
    );

    return Report(
      id: dto.id,
      targetType: dto.targetType,
      targetId: dto.targetId,
      reasonCode: dto.reasonCode,
      status: dto.status,
      createdAt: dto.createdAt,
    );
  }
}
