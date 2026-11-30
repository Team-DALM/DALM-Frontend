import '../entities/postcard.dart';

abstract interface class PostcardRepository {
  Future<Postcard> sendPostcard({
    required String matchId,
    required String content,
    required String idempotencyKey,
  });
}
