import 'package:json_annotation/json_annotation.dart';

import 'notification_dto.dart';

part 'notification_list_dto.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
final class NotificationListDto {
  const NotificationListDto({
    required this.items,
    required this.unreadCount,
    required this.nextCursor,
    required this.hasNext,
  });

  final List<NotificationDto> items;
  final int unreadCount;
  final String? nextCursor;
  final bool hasNext;

  factory NotificationListDto.fromJson(Map<String, dynamic> json) {
    return _$NotificationListDtoFromJson(json);
  }
}
