import '../../domain/entities/postcard.dart';
import '../../domain/repositories/postcard_repository.dart';
import '../datasources/postcard_remote_data_source.dart';
import '../dtos/postcard_dto.dart';

final class PostcardRepositoryImpl implements PostcardRepository {
  const PostcardRepositoryImpl(this._remoteDataSource);

  final PostcardRemoteDataSource _remoteDataSource;

  @override
  Future<Postcard> sendPostcard({
    required String matchId,
    required String content,
    required String idempotencyKey,
  }) async {
    final dto = await _remoteDataSource.sendPostcard(
      matchId: matchId,
      content: content,
      idempotencyKey: idempotencyKey,
    );

    return Postcard(
      id: dto.id,
      matchId: dto.matchId,
      sender: _toUser(dto.sender),
      receiver: _toUser(dto.receiver),
      content: dto.content,
      isRead: dto.isRead,
      readAt: dto.readAt,
      sentAt: dto.sentAt,
      momentThumbnailUrl: dto.momentThumbnailUrl,
    );
  }

  PostcardUser _toUser(PostcardUserDto dto) {
    return PostcardUser(
      id: dto.id,
      nickname: dto.nickname,
      profileImageUrl: dto.profileImageUrl,
    );
  }
}
