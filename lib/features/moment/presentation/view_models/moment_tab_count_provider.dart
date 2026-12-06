import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/moment_data_providers.dart';
import '../../domain/entities/moment_status.dart';
import 'moment_list_view_model.dart';

/// 현재 로드된 목록을 재사용하고, 남은 페이지만 조회해 전체 개수를 계산한다.
final momentTabCountProvider = FutureProvider.autoDispose
    .family<int?, MomentStatus>((ref, status) async {
      final repository = ref.watch(momentRepositoryProvider);
      final list = ref.watch(
        momentListViewModelProvider(status).select((state) {
          final value = state.asData?.value;
          return (
            items: value?.items,
            hasNext: value?.hasNext,
            cursor: value?.nextCursor,
          );
        }),
      );
      final items = list.items;
      if (items == null) return null;

      final ids = items.map((moment) => moment.photoId).toSet();
      var hasNext = list.hasNext ?? false;
      var cursor = list.cursor;
      final visited = <String>{};
      while (hasNext) {
        if (cursor == null || cursor.isEmpty || !visited.add(cursor)) {
          return null;
        }
        final page = await repository.getMoments(
          status: status,
          cursor: cursor,
        );
        if (!ref.mounted) return null;
        ids.addAll(page.items.map((moment) => moment.photoId));
        hasNext = page.hasNext;
        cursor = page.nextCursor;
      }
      return ids.length;
    }, retry: (_, _) => null);
