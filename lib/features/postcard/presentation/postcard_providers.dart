import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_provider.dart';
import '../data/dio_postcard_repository.dart';
import '../domain/postcard_repository.dart';

final postcardRepositoryProvider = Provider<PostcardRepository>(
  (ref) => DioPostcardRepository(ref.watch(dioProvider)),
);

typedef PostcardMessage = ({Postcard postcard, PostcardFolder folder});

final class PostcardThread {
  const PostcardThread({required this.matchId, required this.messages});

  final String? matchId;
  final List<PostcardMessage> messages;

  PostcardMessage get latest => messages.last;
  String get partnerName => latest.folder == PostcardFolder.received
      ? latest.postcard.sender
      : latest.postcard.receiver;

  Iterable<String> get unreadIds => messages
      .where(
        (message) =>
            message.folder == PostcardFolder.received &&
            !message.postcard.isRead,
      )
      .map((message) => message.postcard.id);
}

final postcardArchiveProvider =
    AsyncNotifierProvider.autoDispose<
      PostcardArchiveController,
      List<PostcardThread>
    >(PostcardArchiveController.new, retry: (_, _) => null);

final class PostcardArchiveController
    extends AsyncNotifier<List<PostcardThread>> {
  @override
  Future<List<PostcardThread>> build() async {
    final repository = ref.watch(postcardRepositoryProvider);
    final folders = await Future.wait([
      for (final folder in PostcardFolder.values)
        _loadFolder(repository, folder),
    ]);
    final groups = <({String id, bool hasMatch}), List<PostcardMessage>>{};
    for (final message in folders.expand((messages) => messages)) {
      final postcard = message.postcard;
      final key = (
        id: postcard.matchId ?? postcard.id,
        hasMatch: postcard.matchId != null,
      );
      (groups[key] ??= []).add(message);
    }
    final threads = [
      for (final group in groups.entries)
        PostcardThread(
          matchId: group.key.hasMatch ? group.key.id : null,
          messages: group.value..sort(_compareMessages),
        ),
    ];
    return threads
      ..sort((first, second) => _compareMessages(second.latest, first.latest));
  }

  Future<List<PostcardMessage>> _loadFolder(
    PostcardRepository repository,
    PostcardFolder folder,
  ) async {
    final messages = <String, PostcardMessage>{};
    final visitedCursors = <String>{};
    String? cursor;
    do {
      final page = await repository.list(folder, cursor: cursor);
      for (final postcard in page.items) {
        messages.putIfAbsent(
          postcard.id,
          () => (postcard: postcard, folder: folder),
        );
      }
      cursor = page.nextCursor;
      if (cursor != null && !visitedCursors.add(cursor)) {
        throw const FormatException('엽서 목록의 페이지가 반복됩니다.');
      }
    } while (cursor != null);
    return messages.values.toList();
  }

  Future<Set<String>> markRead(Set<String> ids) async {
    final repository = ref.read(postcardRepositoryProvider);
    final updated = <String, Postcard>{};
    final failed = <String>{};
    await Future.wait(
      ids.map((id) async {
        try {
          updated[id] = await repository.markRead(id);
        } catch (_) {
          failed.add(id);
        }
      }),
    );
    final threads = ref.mounted ? state.asData?.value : null;
    if (threads != null && updated.isNotEmpty) {
      state = AsyncData([
        for (final thread in threads)
          PostcardThread(
            matchId: thread.matchId,
            messages: [
              for (final message in thread.messages)
                (
                  postcard: updated[message.postcard.id] ?? message.postcard,
                  folder: message.folder,
                ),
            ],
          ),
      ]);
    }
    return failed;
  }

  static int _compareMessages(PostcardMessage first, PostcardMessage second) {
    final date = first.postcard.sentAt.compareTo(second.postcard.sentAt);
    return date == 0 ? first.postcard.id.compareTo(second.postcard.id) : date;
  }
}
