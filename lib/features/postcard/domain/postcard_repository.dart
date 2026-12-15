enum PostcardFolder { received, sent }

/// 받은 엽서의 번역 상태. 서버가 요청 언어(Accept-Language) 기준으로 정한다.
enum PostcardTranslationStatus {
  /// 보낸 사람이 조회했거나, 원문 언어가 화면 언어와 같다.
  notNeeded,

  /// 번역을 기다리는 중. 몇 초 뒤 다시 조회하면 번역이 올 수 있다.
  pending,

  /// [Postcard.translatedContent]가 있다.
  completed,

  /// 번역하지 못했다. 원문을 보여 준다.
  failed;

  static PostcardTranslationStatus parse(Object? value) => switch (value) {
    'PENDING' => pending,
    'COMPLETED' => completed,
    'FAILED' => failed,
    // 옛 서버(필드 없음)와 모르는 값은 번역 없이 원문을 보여 준다.
    _ => notNeeded,
  };
}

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
    this.sourceLanguage,
    this.translatedContent,
    this.translationStatus = PostcardTranslationStatus.notNeeded,
  });

  final String id;
  final String? matchId;
  final String sender;
  final String receiver;
  final String content;
  final bool isRead;
  final DateTime sentAt;
  final String thumbnailUrl;

  /// 원문 언어(`ko`·`en`·`ja`). 모르면 null.
  final String? sourceLanguage;

  /// 화면 언어로 된 번역. 받은 엽서에만 오고, 없으면 null.
  final String? translatedContent;
  final PostcardTranslationStatus translationStatus;

  bool get isTranslated =>
      translationStatus == PostcardTranslationStatus.completed &&
      translatedContent != null;

  /// 목록 미리보기처럼 한 가지만 보여 줄 때 쓰는 글. 번역이 있으면 번역.
  String get displayContent => isTranslated ? translatedContent! : content;
}

final class PostcardPage {
  const PostcardPage({required this.items, this.nextCursor});

  final List<Postcard> items;
  final String? nextCursor;
}

abstract interface class PostcardRepository {
  Future<PostcardPage> list(
    PostcardFolder folder, {
    String? cursor,
    String? matchId,
  });
  Future<Postcard> detail(String id);
  Future<Postcard> markRead(String id);
}
