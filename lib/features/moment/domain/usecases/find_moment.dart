import '../../../../l10n/l10n.dart';
import '../entities/moment_status.dart';
import '../entities/moment_summary.dart';
import '../repositories/moment_repository.dart';

/// 별도 상세 API가 제공되기 전까지 기존 목록에서 사진을 찾는다.
final class FindMoment {
  const FindMoment(this._repository);

  final MomentRepository _repository;

  Future<MomentSummary?> call(String photoId) async {
    for (final status in [
      MomentStatus.searching,
      MomentStatus.expired,
      MomentStatus.matched,
    ]) {
      String? cursor;
      final requestedCursors = <String>{};
      while (true) {
        final page = await _repository.getMoments(
          status: status,
          cursor: cursor,
        );
        for (final moment in page.items) {
          if (moment.photoId == photoId) return moment;
        }
        if (!page.hasNext) break;
        final next = page.nextCursor;
        if (next == null || !requestedCursors.add(next)) {
          throw FormatException(DalmL10n.current.momentListInvalidNextPage);
        }
        cursor = next;
      }
    }
    return null;
  }
}
