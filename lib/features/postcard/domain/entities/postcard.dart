final class PostcardUser {
  const PostcardUser({
    required this.id,
    required this.nickname,
    required this.profileImageUrl,
  });

  final String id;
  final String nickname;
  final String? profileImageUrl;
}

final class Postcard {
  const Postcard({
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
  final PostcardUser sender;
  final PostcardUser receiver;
  final String content;
  final bool isRead;
  final DateTime? readAt;
  final DateTime sentAt;
  final String momentThumbnailUrl;
}
