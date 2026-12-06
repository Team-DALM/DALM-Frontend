// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'moment_page_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MomentPageDto _$MomentPageDtoFromJson(Map<String, dynamic> json) =>
    MomentPageDto(
      items: (json['items'] as List<dynamic>)
          .map((e) => MomentSummaryDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      hasNext: json['has_next'] as bool,
      nextCursor: json['next_cursor'] as String?,
      searchingCount: (json['searching_count'] as num?)?.toInt(),
      matchedCount: (json['matched_count'] as num?)?.toInt(),
      expiredCount: (json['expired_count'] as num?)?.toInt(),
    );
