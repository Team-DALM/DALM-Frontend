import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_provider.dart';
import '../data/dio_postcard_repository.dart';
import '../domain/postcard_repository.dart';

final postcardRepositoryProvider = Provider<PostcardRepository>(
  (ref) => DioPostcardRepository(ref.watch(dioProvider)),
);

final postcardFolderProvider = AsyncNotifierProvider.autoDispose
    .family<PostcardFolderController, PostcardPage, PostcardFolder>(
      PostcardFolderController.new,
      retry: (_, _) => null,
    );

final class PostcardFolderController extends AsyncNotifier<PostcardPage> {
  PostcardFolderController(this.folder);
  final PostcardFolder folder;
  bool _loadingMore = false;
  final _visitedCursors = <String>{};

  @override
  Future<PostcardPage> build() =>
      ref.watch(postcardRepositoryProvider).list(folder);

  Future<void> loadMore() async {
    final previous = state.asData;
    final page = previous?.value;
    final cursor = page?.nextCursor;
    if (previous == null || page == null || cursor == null || _loadingMore) {
      return;
    }
    if (_visitedCursors.contains(cursor)) {
      throw const FormatException('엽서 목록의 페이지가 반복됩니다.');
    }
    _loadingMore = true;
    try {
      final next = await ref
          .read(postcardRepositoryProvider)
          .list(folder, cursor: cursor);
      if (!ref.mounted || !identical(state, previous)) return;
      _visitedCursors.add(cursor);
      final merged = {
        for (final item in [...page.items, ...next.items]) item.id: item,
      };
      state = AsyncData(
        PostcardPage(
          items: merged.values.toList(),
          nextCursor: next.nextCursor,
        ),
      );
    } finally {
      _loadingMore = false;
    }
  }
}

final postcardDetailProvider = FutureProvider.autoDispose
    .family<Postcard, PostcardDetailKey>((ref, key) {
      return ref.watch(postcardRepositoryProvider).detail(key.id);
    }, retry: (_, _) => null);

final markPostcardReadProvider = Provider<Future<void> Function(String)>((ref) {
  final repository = ref.watch(postcardRepositoryProvider);
  return (id) async {
    await repository.markRead(id);
    if (ref.mounted) {
      ref.invalidate(postcardFolderProvider(PostcardFolder.received));
    }
  };
});
