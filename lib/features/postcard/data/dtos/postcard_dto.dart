final class PostcardUserDto {
  const PostcardUserDto({
    required this.id,
    required this.nickname,
    required this.profileImageUrl,
  });

  final String id;
  final String nickname;
  final String? profileImageUrl;

  factory PostcardUserDto.fromJson(Map<String, dynamic> json) {
    return PostcardUserDto(
      id: json['id'] as String,
      nickname: json['nickname'] as String,
      profileImageUrl: json['profile_image_url'] as String?,
    );
  }
}

final class PostcardDto {
  const PostcardDto({
    required this.id,
    required this.matchId,
    required this.sender,
    required this.receiver,
    required this.content,
    required this.isRead,
    required this.readAt,
    required this.sentAt,
    required this.momentThumbnailUrl,
  });

  final String id;
  final String matchId;
  final PostcardUserDto sender;
  final PostcardUserDto receiver;
  final String content;
  final bool isRead;
  final DateTime? readAt;
  final DateTime sentAt;
  final String momentThumbnailUrl;

  factory PostcardDto.fromJson(Map<String, dynamic> json) {
    final sender = json['sender'];
    final receiver = json['receiver'];

    if (sender is! Map || receiver is! Map) {
      throw const FormatException('엽서 사용자 응답 형식이 올바르지 않습니다.');
    }

    final readAt = json['read_at'];

    return PostcardDto(
      id: json['id'] as String,
      matchId: json['match_id'] as String,
      sender: PostcardUserDto.fromJson(Map<String, dynamic>.from(sender)),
      receiver: PostcardUserDto.fromJson(Map<String, dynamic>.from(receiver)),
      content: json['content'] as String,
      isRead: json['is_read'] as bool,
      readAt: readAt == null ? null : DateTime.parse(readAt as String),
      sentAt: DateTime.parse(json['sent_at'] as String),
      momentThumbnailUrl: json['moment_thumbnail_url'] as String,
    );
  }
}
