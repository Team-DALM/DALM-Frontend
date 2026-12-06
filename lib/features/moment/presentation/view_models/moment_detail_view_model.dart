import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/moment_data_providers.dart';
import '../../domain/entities/moment_status.dart';
import '../../domain/entities/moment_summary.dart';
import '../../domain/usecases/find_moment.dart';
import 'moment_list_view_model.dart';

final momentDetailViewModelProvider = FutureProvider.autoDispose
    .family<MomentSummary?, String>((ref, photoId) async {
      // 목록에서 진입할 때는 이미 조회한 항목을 바로 사용한다.
      for (final status in [
        MomentStatus.searching,
        MomentStatus.expired,
        MomentStatus.matched,
      ]) {
        final listProvider = momentListViewModelProvider(status);
        if (!ref.exists(listProvider)) continue;
        final items = ref.read(listProvider).value?.items;
        if (items == null) continue;
        for (final moment in items) {
          if (moment.photoId == photoId) return moment;
        }
      }
      return FindMoment(ref.watch(momentRepositoryProvider))(photoId);
    }, retry: (retryCount, error) => null);
