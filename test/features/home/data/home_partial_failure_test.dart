import 'package:dalm/features/home/data/datasources/home_remote_data_source.dart';
import 'package:dalm/features/home/data/dtos/home_recent_match_data_dto.dart';
import 'package:dalm/features/home/data/dtos/home_searching_moment_list_dto.dart';
import 'package:dalm/features/home/data/dtos/home_today_data_dto.dart';
import 'package:dalm/features/home/data/repositories/home_repository_impl.dart';
import 'package:dalm/features/home/domain/entities/home_overview.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('최근 매칭이 실패해도 오늘 사진 등록과 탐색 결과는 유지한다', () async {
    final result = await HomeRepositoryImpl(_PartialHome()).getHomeOverview();

    expect(result.canRegister, isTrue);
    expect(result.searchingMoments, isEmpty);
    expect(result.failedSections, {HomeSection.recentMatch});
  });
}

class _PartialHome implements HomeRemoteDataSource {
  @override
  Future<HomeTodayDataDto> getToday() async =>
      const HomeTodayDataDto(canRegister: true, photo: null);

  @override
  Future<HomeSearchingMomentListDto> getSearchingMoments() async =>
      const HomeSearchingMomentListDto(items: []);

  @override
  Future<HomeRecentMatchDataDto> getRecentMatch() async =>
      throw StateError('recent match unavailable');
}
