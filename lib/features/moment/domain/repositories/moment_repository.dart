import '../entities/moment_page.dart';
import '../entities/moment_status.dart';

/// 순간 데이터에 접근하기 위한 Domain Rule
/// 데이터를 서버에서 가져오는 지, 로컬에서 가져오는 지는 알지 못한다.

abstract interface class MomentRepository {
  Future<MomentPage> getMoments({
    required MomentStatus status,
    String? month,
    String? cursor,
    int size = 20,
  });
}
