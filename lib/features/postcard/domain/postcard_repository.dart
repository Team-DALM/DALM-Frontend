enum PostcardFolder { received, sent }

typedef PostcardDetailKey = ({String id, PostcardFolder? folder});

final class Postcard {
  const Postcard({
    required this.id,
    this.matchId,
    required this.sender,
    required this.receiver,
    required this.content,
    required this.isRead,
    required this.sentAt,
    required this.thumbnailUrl,
  });

  final String id;
  final String? matchId;
  final String sender;
  final String receiver;
  final String content;
  final bool isRead;
  final DateTime sentAt;
  final String thumbnailUrl;
}

final class PostcardPage {
  const PostcardPage({required this.items, this.nextCursor});

  final List<Postcard> items;
  final String? nextCursor;
}

abstract interface class PostcardRepository {
  Future<PostcardPage> list(PostcardFolder folder, {String? cursor});
  Future<Postcard> detail(String id);
  Future<Postcard> markRead(String id);
}
