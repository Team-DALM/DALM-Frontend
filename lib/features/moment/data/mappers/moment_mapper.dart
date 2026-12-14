import '../../../../l10n/l10n.dart';
import '../../domain/entities/moment_page.dart';
import '../../domain/entities/moment_status.dart';
import '../../domain/entities/moment_summary.dart';
import '../dtos/moment_page_dto.dart';
import '../dtos/moment_summary_dto.dart';

/// 순간 관련 DTO를 Domain Entity로 변환한다.
final class MomentMapper {
  const MomentMapper._();

  /// 목록 API 응답 DTO를 페이지 Entity로 변환한다.
  static MomentPage toPageEntity(MomentPageDto dto, {MomentStatus? status}) {
    return MomentPage(
      items: List.unmodifiable(dto.items.map(toSummaryEntity)),
      hasNext: dto.hasNext,
      nextCursor: dto.nextCursor,
      totalCount: switch (status) {
        MomentStatus.searching => dto.searchingCount,
        MomentStatus.matched => dto.matchedCount,
        MomentStatus.expired => dto.expiredCount,
        _ => null,
      },
    );
  }

  /// 순간 한 건의 DTO를 목록용 Entity로 변환한다.
  static MomentSummary toSummaryEntity(MomentSummaryDto dto) {
    final status = _toMomentStatus(dto.status);

    _validateStatusData(dto, status);

    return MomentSummary(
      photoId: dto.photoId,
      imageUrl: dto.imageUrl,
      aiTitle: dto.aiTitle,
      status: status,
      registeredAt: dto.registeredAt,
      searchExpiresAt: dto.searchExpiresAt,
      remainingDays: dto.remainingDays,
      matchId: dto.matchId,
      matchedAt: dto.matchedAt,
      postcardStatus: switch (dto.postcardPermission) {
        'CAN_SEND' => MomentPostcardStatus.notSent,
        'WAITING_FOR_FIRST' ||
        'WAITING_FOR_REPLY' => MomentPostcardStatus.waiting,
        'BLOCKED' => MomentPostcardStatus.blocked,
        _ => null,
      },
    );
  }

  /// 서버의 문자열 상태를 앱에서 사용하는 enum으로 변환한다.
  static MomentStatus _toMomentStatus(String status) {
    return switch (status.toUpperCase()) {
      'SEARCHING' => MomentStatus.searching,
      'MATCHED' => MomentStatus.matched,
      'EXPIRED' => MomentStatus.expired,
      'HIDDEN' => MomentStatus.hidden,
      _ => throw FormatException(
        DalmL10n.current.momentUnsupportedStatus(status),
      ),
    };
  }

  /// 상태별로 반드시 필요한 데이터가 존재하는지 검사한다.
  static void _validateStatusData(MomentSummaryDto dto, MomentStatus status) {
    switch (status) {
      case MomentStatus.searching:
        if (dto.searchExpiresAt == null || dto.remainingDays == null) {
          throw FormatException(DalmL10n.current.momentSearchingDataMissing);
        }

      case MomentStatus.matched:
        if (dto.matchId == null || dto.matchedAt == null) {
          throw FormatException(DalmL10n.current.momentMatchedDataMissing);
        }

      case MomentStatus.expired:
      case MomentStatus.hidden:
        break;
    }
  }
}
