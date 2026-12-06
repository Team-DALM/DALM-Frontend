import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/match_data_providers.dart';
import '../../domain/entities/match_detail.dart';

final matchDetailViewModelProvider = FutureProvider.autoDispose
    .family<MatchDetail?, String>((ref, matchId) {
      return ref.watch(matchRepositoryProvider).getMatchDetail(matchId);
    }, retry: (retryCount, error) => null);
