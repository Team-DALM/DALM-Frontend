import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/match_data_providers.dart';
import '../../domain/entities/match_detail.dart';

final matchEvaluationViewModelProvider = FutureProvider.autoDispose
    .family<MatchDetail, String>((ref, matchId) {
      return ref.watch(matchRepositoryProvider).getMatchDetail(matchId);
      // 자동 재시도를 끄지 않으면 30초 넘게 뼈대만 보이고 다시 시도 버튼이 늦게 나온다.
    }, retry: (_, _) => null);
