import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../../../core/network/execute_api_call.dart';
import '../../domain/repositories/match_repository.dart';
import '../datasources/match_remote_data_source.dart';
import '../repositories/match_repository_impl.dart';

final matchRemoteDataSourceProvider = Provider<MatchRemoteDataSource>((ref) {
  return DioMatchRemoteDataSource(ref.watch(dioProvider));
});

final matchRepositoryProvider = Provider<MatchRepository>((ref) {
  return MatchRepositoryImpl(ref.watch(matchRemoteDataSourceProvider));
});

final markMatchViewedProvider = Provider<Future<void> Function(String)>((ref) {
  final dio = ref.watch(dioProvider);
  return (id) => executeApiCall(() async {
    await dio.patch<void>('matches/${Uri.encodeComponent(id)}/viewed');
  });
});

final updateMatchVisibilityProvider =
    Provider<Future<void> Function(String, bool)>((ref) {
      final dio = ref.watch(dioProvider);

      return (matchId, hidden) => executeApiCall(() async {
        final response = await dio.patch<Map<String, dynamic>>(
          'matches/${Uri.encodeComponent(matchId)}/visibility',
          data: {'hidden': hidden},
        );
        final data = response.data?['data'];

        if (data is! Map ||
            data['match_id'] != matchId ||
            data['hidden'] != hidden) {
          throw DioException(
            requestOptions: response.requestOptions,
            response: response,
            type: DioExceptionType.badResponse,
            message: '매칭 숨김 상태 응답이 올바르지 않습니다.',
          );
        }
      });
    });

final setMatchRatingProvider =
    Provider<Future<void> Function(String, String)>((ref) {
      final remoteDataSource = ref.watch(matchRemoteDataSourceProvider);
      return remoteDataSource.setMatchRating;
    });
