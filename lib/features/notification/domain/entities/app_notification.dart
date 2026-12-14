final class AppNotification {
  const AppNotification({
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

  /// 알림 줄 오른쪽에 붙이는 내 장면 사진. 없으면 글만 보인다.
  final String? myImageUrl;

  /// 내 장면 위에 겹쳐 붙이는 상대 장면 사진.
  final String? partnerImageUrl;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      type: type,
      title: title,
      message: message,
      targetType: targetType,
      targetId: targetId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
      myImageUrl: myImageUrl,
      partnerImageUrl: partnerImageUrl,
    );
  }
}
