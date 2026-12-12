import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/moment_data_providers.dart';
import '../../domain/entities/moment_status.dart';
import 'moment_list_view_model.dart';

/// 서버 집계를 우선 표시하고, 집계가 없는 응답은 목록에서 계산한다.
final momentTabCountProvider = FutureProvider.autoDispose
    .family<int?, MomentStatus>((ref, status) async {
      final repository = ref.watch(momentRepositoryProvider);
      final month = ref.watch(momentMonthProvider);
      final list = ref.watch(
        momentListViewModelProvider(status).select((state) {
          final value = state.asData?.value;
          return (
            items: value?.items,
            totalCount: value?.totalCount,
            hasNext: value?.hasNext,
            cursor: value?.nextCursor,
          );
        }),
      );
      if (list.totalCount case final totalCount?) return totalCount;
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
          month: month,
        );
        if (!ref.mounted) return null;
        ids.addAll(page.items.map((moment) => moment.photoId));
        hasNext = page.hasNext;
        cursor = page.nextCursor;
      }
      return ids.length;
    }, retry: (_, _) => null);
