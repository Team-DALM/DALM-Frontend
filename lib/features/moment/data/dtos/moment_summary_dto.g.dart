// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'moment_summary_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MomentSummaryDto _$MomentSummaryDtoFromJson(Map<String, dynamic> json) =>
    MomentSummaryDto(
      photoId: json['photo_id'] as String,
      imageUrl: json['image_url'] as String,
      status: json['status'] as String,
      registeredAt: DateTime.parse(json['registered_at'] as String),
      aiTitle: json['ai_title'] as String?,
      searchExpiresAt: json['search_expires_at'] == null
          ? null
          : DateTime.parse(json['search_expires_at'] as String),
      remainingDays: (json['remaining_days'] as num?)?.toInt(),
      matchId: json['match_id'] as String?,
      matchedAt: json['matched_at'] == null
          ? null
          : DateTime.parse(json['matched_at'] as String),
      postcardPermission: json['postcard_permission'] as String?,
    );
