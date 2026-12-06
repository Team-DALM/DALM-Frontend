import '../entities/match_detail.dart';

abstract interface class MatchRepository {
  Future<MatchDetail?> getMatchDetail(String matchId);
}
