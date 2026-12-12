import '../../domain/entities/moment_page.dart';
import '../../domain/entities/moment_status.dart';
import '../../domain/repositories/moment_repository.dart';
import '../datasources/moment_remote_data_source.dart';
import '../mappers/moment_mapper.dart';

/// 순간 Repository 실제 구현체.
/// 서버에서 DTO를 가져온 뒤, Mapper를 통해 Domain Entity로 변환한다.

final class MomentRepositoryImpl implements MomentRepository {
  MomentRepositoryImpl(this._remoteDataSource);

  final MomentRemoteDataSource _remoteDataSource;

  @override
  Future<MomentPage> getMoments({
    required MomentStatus status,
    String? month,
    String? cursor,
    int size = 20,
  }) async {
    final pageDto = await _remoteDataSource.getMoments(
      status: _toApiStatus(status),
      month: month,
      cursor: cursor,
      size: size,
    );
    return MomentMapper.toPageEntity(pageDto, status: status);
  }

  /// 프론트의 상태 enum을 백엔드 쿼리 문자열로 변환한다.
  String _toApiStatus(MomentStatus status) {
    return switch (status) {
      MomentStatus.searching => 'SEARCHING',
      MomentStatus.matched => 'MATCHED',
      MomentStatus.expired => 'EXPIRED',
      MomentStatus.hidden => 'HIDDEN',
    };
  }
}
