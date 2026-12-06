import 'package:json_annotation/json_annotation.dart';

part 'moment_summary_dto.g.dart';

/// 순간들 목록 API에서 순간 한 건의 JSON을 받는 DTO.
///
/// DTO에서는 서버가 보내는 상태를 우선 String으로 받고,
/// Mapper에서 MomentStatus enum으로 변환한다.
@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
final class MomentSummaryDto {
  const MomentSummaryDto({
    required this.photoId,
    required this.imageUrl,
    required this.status,
    required this.registeredAt,
    this.aiTitle,
    this.searchExpiresAt,
    this.remainingDays,
    this.matchId,
    this.matchedAt,
    this.postcardPermission,
  });

  /// 사진 고유 ID
  final String photoId;

  /// 목록에 표시할 사진 주소
  final String imageUrl;

  /// AI가 생성한 사진 제목
  final String? aiTitle;

  /// 서버의 순간 상태
  ///
  /// SEARCHING, MATCHED, EXPIRED 등이 들어온다.
  final String status;

  /// 사진 등록 시각
  final DateTime registeredAt;

  /// 탐색 종료 예정 시각
  final DateTime? searchExpiresAt;

  /// 탐색 종료까지 남은 일수
  final int? remainingDays;

  /// 매칭 고유 ID
  ///
  /// MATCHED 상태에서만 값이 존재한다.
  final String? matchId;

  /// 매칭 완료 시각
  ///
  /// MATCHED 상태에서만 값이 존재한다.
  final DateTime? matchedAt;
  final String? postcardPermission;

  factory MomentSummaryDto.fromJson(Map<String, dynamic> json) {
    return _$MomentSummaryDtoFromJson(json);
  }
}
