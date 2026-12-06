import 'package:json_annotation/json_annotation.dart';

import 'moment_summary_dto.dart';

part 'moment_page_dto.g.dart';

/// 순간들 목록 API의 페이지네이션 응답 DTO.
///
/// 서버 응답의 data 내부에 들어 있는
/// items, next_cursor, has_next 값을 받는다.
@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
final class MomentPageDto {
  const MomentPageDto({
    required this.items,
    required this.hasNext,
    this.nextCursor,
    this.searchingCount,
    this.matchedCount,
    this.expiredCount,
  });

  /// 현재 페이지에서 조회한 순간 목록
  final List<MomentSummaryDto> items;

  /// 다음 페이지 존재 여부
  final bool hasNext;
  final int? searchingCount;
  final int? matchedCount;
  final int? expiredCount;

  /// 다음 페이지 요청에 사용할 커서
  ///
  /// 다음 페이지가 없으면 null이다.
  final String? nextCursor;

  factory MomentPageDto.fromJson(Map<String, dynamic> json) {
    return _$MomentPageDtoFromJson(json);
  }
}
