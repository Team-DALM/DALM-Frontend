import 'package:json_annotation/json_annotation.dart';

part 'notification_dto.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
final class NotificationDto {
  const NotificationDto({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.targetType,
    required this.targetId,
    required this.isRead,
    required this.createdAt,
  });

  final String id;
  final String type;
  final String title;
  final String message;
  final String? targetType;
  final String? targetId;
  final bool isRead;
  final DateTime createdAt;

  factory NotificationDto.fromJson(Map<String, dynamic> json) {
    return _$NotificationDtoFromJson(json);
  }
}
