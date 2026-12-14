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
    this.myImageUrl,
    this.partnerImageUrl,
  });

  final String id;
  final String type;
  final String title;
  final String message;
  final String? targetType;
  final String? targetId;
  final bool isRead;
  final DateTime createdAt;

  /// 알림과 이어진 내 장면 사진. 사진이 없는 알림은 null.
  final String? myImageUrl;

  /// 닮은 순간이나 엽서에 붙은 상대 장면 사진. 없으면 null.
  final String? partnerImageUrl;

  factory NotificationDto.fromJson(Map<String, dynamic> json) {
    return _$NotificationDtoFromJson(json);
  }
}
