// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_list_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationListDto _$NotificationListDtoFromJson(Map<String, dynamic> json) =>
    NotificationListDto(
      items: (json['items'] as List<dynamic>)
          .map((e) => NotificationDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      unreadCount: (json['unread_count'] as num).toInt(),
      nextCursor: json['next_cursor'] as String?,
      hasNext: json['has_next'] as bool,
    );
