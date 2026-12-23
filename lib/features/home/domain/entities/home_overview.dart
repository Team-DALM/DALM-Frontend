import 'home_recent_match.dart';
import 'home_searching_moment.dart';
import 'home_today_photo.dart';

enum HomeSection { today, searching, recentMatch }

final class HomeOverview {
  const HomeOverview({
    required this.canRegister,
    required this.todayPhoto,
    required this.searchingMoments,
    required this.recentMatch,
    required this.unviewedMatchCount,
    this.failedSections = const {},
  });

  final Set<HomeSection> failedSections;

  // 오늘 새로운 사진을 등록할 수 있는지 여부
  final bool canRegister;

  // 오늘 사진이 없으면 null
  final HomeTodayPhoto? todayPhoto;

  // 오늘을 제외한 탐색 중인 과거 사진 목록
  final List<HomeSearchingMoment> searchingMoments;

  // 과거 사진에서 가장 최근에 발생한 매칭
  final HomeRecentMatch? recentMatch;

  // 사용자가 아직 확인하지 않은 과거 매칭 개수
  final int unviewedMatchCount;

  /// 이번에 받지 못한 구역을 [previous]에 있던 내용으로 채운다.
  ///
  /// 채운 구역은 [failedSections]에서 빠지고, 보여 줄 것이 없는 구역만 남는다.
  HomeOverview keepingLoadedFrom(HomeOverview previous, {DateTime? now}) {
    if (failedSections.isEmpty) return this;
    bool keeps(HomeSection section) =>
        failedSections.contains(section) &&
        !previous.failedSections.contains(section);

    final registeredAt = previous.todayPhoto?.registeredAt;
    // 날이 바뀌었으면 어제 사진이 오늘 사진으로 남지 않게 한다.
    final keepsToday =
        keeps(HomeSection.today) &&
        (registeredAt == null
            ? previous.canRegister
            : _koreanDay(registeredAt) == _koreanDay(now ?? DateTime.now()));
    final keepsSearching = keeps(HomeSection.searching);
    final keepsRecent = keeps(HomeSection.recentMatch);
    return HomeOverview(
      canRegister: keepsToday ? previous.canRegister : canRegister,
      todayPhoto: keepsToday ? previous.todayPhoto : todayPhoto,
      searchingMoments: keepsSearching
          ? previous.searchingMoments
          : searchingMoments,
      recentMatch: keepsRecent ? previous.recentMatch : recentMatch,
      unviewedMatchCount: keepsRecent
          ? previous.unviewedMatchCount
          : unviewedMatchCount,
      failedSections: {
        for (final section in failedSections)
          if (!switch (section) {
            HomeSection.today => keepsToday,
            HomeSection.searching => keepsSearching,
            HomeSection.recentMatch => keepsRecent,
          })
            section,
      },
    );
  }

  /// 서버의 '오늘'은 한국 시간 기준이다.
  static DateTime _koreanDay(DateTime date) {
    final korean = date.toUtc().add(const Duration(hours: 9));
    return DateTime.utc(korean.year, korean.month, korean.day);
  }
}
