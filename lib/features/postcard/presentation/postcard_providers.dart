import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_provider.dart';
import '../../moment/data/providers/moment_data_providers.dart';
import '../../moment/domain/entities/moment_status.dart';
import '../data/dio_postcard_repository.dart';
import '../domain/postcard_repository.dart';

final postcardRepositoryProvider = Provider<PostcardRepository>(
  (ref) => DioPostcardRepository(ref.watch(dioProvider)),
);

typedef PostcardMessage = ({Postcard postcard, PostcardFolder folder});

extension PostcardMessageSeal on PostcardMessage {
  /// 받았지만 아직 봉인을 떼지 않은 엽서.
  bool get isSealed => folder == PostcardFolder.received && !postcard.isRead;
}

final class PostcardThread {
  const PostcardThread({required this.matchId, required this.messages});

  final String? matchId;
  final List<PostcardMessage> messages;

  PostcardMessage get latest => messages.last;
  String get partnerName => latest.folder == PostcardFolder.received
      ? latest.postcard.sender
      : latest.postcard.receiver;

  /// 번역을 기다리는 받은 엽서.
  Iterable<String> get pendingTranslationIds => messages
      .where(
        (message) =>
            message.folder == PostcardFolder.received &&
            message.postcard.translationStatus ==
                PostcardTranslationStatus.pending,
      )
      .map((message) => message.postcard.id);

  Iterable<String> get unreadIds => messages
      .where((message) => message.isSealed)
      .map((message) => message.postcard.id);
}

/// 엽서 한 장. 봉인을 떼고 읽는 화면에 쓴다.
final postcardTargetProvider = AsyncNotifierProvider.autoDispose
    .family<PostcardTargetController, Postcard, String>(
      PostcardTargetController.new,
      retry: (_, _) => null,
    );

final class PostcardTargetController extends AsyncNotifier<Postcard> {
  PostcardTargetController(this.id);

  final String id;

  @override
  Future<Postcard> build() => ref.watch(postcardRepositoryProvider).detail(id);

  /// 읽음으로 바꾼다. 바꾸지 못하면 false.
  Future<bool> markRead() =>
      _replaceWith(ref.read(postcardRepositoryProvider).markRead);

  /// 번역이 왔는지 다시 확인한다. 실패하면 지금 내용을 그대로 둔다.
  Future<void> recheck() =>
      _replaceWith(ref.read(postcardRepositoryProvider).detail);

  Future<bool> _replaceWith(Future<Postcard> Function(String id) load) async {
    // 응답이 오기 전에 화면을 나가도 떠 있는 목록에는 반영한다.
    final keepAlive = ref.keepAlive();
    try {
      final postcard = await load(id);
      if (!ref.mounted) return true;
      state = AsyncData(postcard);
      final matchId = postcard.matchId;
      if (ref.exists(postcardArchiveProvider)) {
        ref.read(postcardArchiveProvider.notifier)._recordUpdates({
          id: postcard,
        });
      }
      if (matchId != null &&
          ref.exists(postcardConversationProvider(matchId))) {
        ref.read(postcardConversationProvider(matchId).notifier)._recordUpdates(
          {id: postcard},
        );
      }
      return true;
    } on Object {
      return false;
    } finally {
      keepAlive.close();
    }
  }
}

final postcardArchiveProvider =
    AsyncNotifierProvider.autoDispose<
      PostcardArchiveController,
      PostcardArchive
    >(PostcardArchiveController.new, retry: (_, _) => null);

/// 매칭 ID별 순간. 엽서 목록에는 장면 제목과 발송 권한이 없어 따로 받는다.
/// 순간들 탭의 연월 필터와 독립적으로 조회한다.
final postcardMatchedMomentsProvider = FutureProvider.autoDispose((ref) async {
  ref.watch(
    postcardArchiveProvider.select(
      (s) => s.value?.threads.firstOrNull?.latest.postcard.id,
    ),
  );
  final page = await ref
      .watch(momentRepositoryProvider)
      .getMoments(status: MomentStatus.matched, size: 50);
  return {
    for (final item in page.items)
      if (item.matchId != null) item.matchId!: item,
  };
}, retry: (_, _) => null);

final postcardConversationProvider = AsyncNotifierProvider.autoDispose
    .family<PostcardArchiveController, PostcardArchive, String>(
      PostcardArchiveController.new,
      retry: (_, _) => null,
    );

final class PostcardArchive {
  PostcardArchive(this._folders, {this.loadingMore = false})
    : threads = _group(
        _folders.values.expand((folder) => folder.messages.values),
      );

  final Map<PostcardFolder, _FolderPage> _folders;
  final List<PostcardThread> threads;
  final bool loadingMore;

  bool get hasMore => _folders.values.any((folder) => folder.hasMore);
  bool get hasError => _folders.values.any((folder) => folder.hasError);

  static List<PostcardThread> _group(Iterable<PostcardMessage> messages) {
    final groups = <({String id, bool hasMatch}), List<PostcardMessage>>{};
    for (final message in messages) {
      final postcard = message.postcard;
      final key = (
        id: postcard.matchId ?? postcard.id,
        hasMatch: postcard.matchId != null,
      );
      (groups[key] ??= []).add(message);
    }
    return [
      for (final entry in groups.entries)
        PostcardThread(
          matchId: entry.key.hasMatch ? entry.key.id : null,
          messages: entry.value..sort(compareMessages),
        ),
    ]..sort((first, second) => compareMessages(second.latest, first.latest));
  }
}

int compareMessages(PostcardMessage first, PostcardMessage second) {
  final date = first.postcard.sentAt.compareTo(second.postcard.sentAt);
  return date == 0 ? first.postcard.id.compareTo(second.postcard.id) : date;
}

final class _FolderPage {
  const _FolderPage({
    this.messages = const {},
    this.nextCursor,
    this.seenCursors = const {},
    this.hasMore = true,
    this.hasError = false,
  });

  final Map<String, PostcardMessage> messages;
  final String? nextCursor;
  final Set<String> seenCursors;
  final bool hasMore;
  final bool hasError;
}

final class PostcardArchiveController extends AsyncNotifier<PostcardArchive> {
  PostcardArchiveController([this.matchId]);

  final String? matchId;
  int _generation = 0;
  final _updates = <String, Postcard>{};

  @override
  Future<PostcardArchive> build() async {
    _generation++;
    _updates.clear();
    final repository = ref.watch(postcardRepositoryProvider);
    return PostcardArchive(
      await _fetchPages(repository, {
        for (final folder in PostcardFolder.values) folder: const _FolderPage(),
      }),
    );
  }

  Future<void> loadMore() async {
    final current = state.asData?.value;
    if (current == null || current.loadingMore || !current.hasMore) return;
    final generation = _generation;
    state = AsyncData(PostcardArchive(current._folders, loadingMore: true));
    final pages = await _fetchPages(
      ref.read(postcardRepositoryProvider),
      current._folders,
    );
    if (!ref.mounted || generation != _generation) return;
    state = AsyncData(PostcardArchive(_applyUpdates(pages)));
  }

  Future<Map<PostcardFolder, _FolderPage>> _fetchPages(
    PostcardRepository repository,
    Map<PostcardFolder, _FolderPage> current,
  ) async {
    return Map.fromEntries(
      await Future.wait(
        current.entries.map(
          (entry) async => MapEntry(
            entry.key,
            entry.value.hasMore
                ? await _fetchPage(repository, entry.key, entry.value)
                : entry.value,
          ),
        ),
      ),
    );
  }

  Future<_FolderPage> _fetchPage(
    PostcardRepository repository,
    PostcardFolder folder,
    _FolderPage current,
  ) async {
    try {
      final page = await repository.list(
        folder,
        cursor: current.nextCursor,
        matchId: matchId,
      );
      final cursor = page.nextCursor;
      if (cursor != null && current.seenCursors.contains(cursor)) {
        throw const FormatException('엽서 목록의 페이지가 반복됩니다.');
      }
      return _FolderPage(
        messages: {
          ...current.messages,
          for (final postcard in page.items)
            if (matchId == null || postcard.matchId == matchId)
              postcard.id: (postcard: postcard, folder: folder),
        },
        nextCursor: cursor,
        seenCursors: {...current.seenCursors, ?cursor},
        hasMore: cursor != null,
      );
    } on Object {
      return _FolderPage(
        messages: current.messages,
        nextCursor: current.nextCursor,
        seenCursors: current.seenCursors,
        hasError: true,
      );
    }
  }

  /// 엽서 몇 장만 다시 받아 바꿔 끼운다. 번역을 기다리는 엽서에 쓴다. 실패한 장은 그대로 둔다.
  Future<void> refreshPostcards(Set<String> ids) async {
    final repository = ref.read(postcardRepositoryProvider);
    final generation = _generation;
    final updated = <String, Postcard>{};
    await Future.wait(
      ids.map((id) async {
        try {
          updated[id] = await repository.detail(id);
        } on Object {
          // 다음 확인 때 다시 받는다.
        }
      }),
    );
    if (!ref.mounted || generation != _generation) return;
    _recordUpdates(updated);
    if (matchId != null && ref.exists(postcardArchiveProvider)) {
      ref.read(postcardArchiveProvider.notifier)._recordUpdates(updated);
    }
  }

  void _recordUpdates(Map<String, Postcard> updated) {
    _updates.addAll(updated);
    final current = state.asData?.value;
    if (current != null && updated.isNotEmpty) {
      state = AsyncData(
        PostcardArchive(
          _applyUpdates(current._folders),
          loadingMore: current.loadingMore,
        ),
      );
    }
  }

  Map<PostcardFolder, _FolderPage> _applyUpdates(
    Map<PostcardFolder, _FolderPage> folders,
  ) => folders.map(
    (folder, page) => MapEntry(
      folder,
      _FolderPage(
        messages: page.messages.map(
          (id, message) => MapEntry(id, (
            postcard: _updates[id] ?? message.postcard,
            folder: folder,
          )),
        ),
        nextCursor: page.nextCursor,
        seenCursors: page.seenCursors,
        hasMore: page.hasMore,
        hasError: page.hasError,
      ),
    ),
  );
}
