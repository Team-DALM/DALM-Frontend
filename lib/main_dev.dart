import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/router/app_router.dart';
import 'app/router/app_routes.dart';
import 'core/bootstrap/bootstrap.dart';
import 'core/config/app_config.dart';
import 'core/network/dio_provider.dart';
import 'core/network/interceptors/auth_interceptor.dart';
import 'core/network/interceptors/language_interceptor.dart';
import 'core/storage/token_storage_provider.dart';
import 'features/home/data/providers/home_data_providers.dart';
import 'features/home/domain/entities/home_overview.dart';
import 'features/home/domain/entities/home_recent_match.dart';
import 'features/home/domain/entities/home_searching_moment.dart';
import 'features/home/domain/entities/home_today_photo.dart';
import 'features/home/domain/repositories/home_repository.dart';

import 'features/match/data/providers/match_data_providers.dart';
import 'features/match/domain/entities/match_detail.dart';
import 'features/match/domain/repositories/match_repository.dart';
import 'features/moment/data/providers/moment_data_providers.dart';
import 'features/moment/domain/entities/moment_page.dart' as moments;
import 'features/moment/domain/entities/moment_status.dart';
import 'features/moment/domain/entities/moment_summary.dart';
import 'features/moment/domain/entities/monthly_moment_summary.dart';
import 'features/moment/domain/entities/moment_management.dart';
import 'features/moment/domain/repositories/moment_management_repository.dart';
import 'features/moment/domain/repositories/moment_repository.dart';
import 'features/notification/data/providers/notification_data_providers.dart';
import 'features/notification/domain/entities/app_notification.dart';
import 'features/notification/domain/entities/notification_page.dart';
import 'features/notification/domain/repositories/notification_repository.dart';
import 'features/notification/presentation/providers/unread_notification_count_provider.dart';
import 'features/postcard/domain/postcard_repository.dart';
import 'features/postcard/presentation/postcard_providers.dart';
import 'features/profile/data/providers/profile_data_providers.dart';
import 'features/profile/domain/entities/profile_login_provider.dart';
import 'features/profile/domain/entities/profile_overview.dart';
import 'features/profile/domain/repositories/profile_repository.dart';
import 'l10n/l10n.dart';

// false: 오늘 사진 탐색 화면 / true: 최근 매칭 아래의 compact 탐색 화면
const _showRecentMatch = bool.fromEnvironment('DALM_PREVIEW_RECENT_MATCH');

// true: 시작 화면(로고 애니메이션)부터 연다. 기본은 순간들 화면에서 바로 시작한다.
const _startAtSplash = bool.fromEnvironment('DALM_PREVIEW_SPLASH');

// 주고받은 엽서가 없는 엽서함을 보려면 --dart-define=DALM_PREVIEW_EMPTY_POSTCARDS=true
const _emptyPostcards = bool.fromEnvironment('DALM_PREVIEW_EMPTY_POSTCARDS');

// 오늘 사진만 있고 탐색 중인 다른 순간이 없는 홈을 보려면
// --dart-define=DALM_PREVIEW_NO_SEARCHING=true
const _noSearching = bool.fromEnvironment('DALM_PREVIEW_NO_SEARCHING');

enum _TodayPreviewState { validating, rejected, searching, matched }

/// 서버가 요청 언어(Accept-Language)로 주는 문구를 흉내 낸다. 화면 언어에 맞는 것을 고른다.
/// 데이터를 받을 때마다 부르므로 앱 언어를 바꾸면 다시 받은 데이터부터 새 언어로 나온다.
String _t(String ko, String en, String ja) =>
    switch (DalmL10n.current.localeName) {
      'en' => en,
      'ja' => ja,
      _ => ko,
    };

/// 시선 태그 표시 이름. 서버의 FEATURE_LABELS(DALM-Backend app/i18n.py)와 같은 값이다.
const _featureLabelNames = {
  '그리운': ('nostalgic', '懐かしい'),
  '차분한': ('calm', '穏やか'),
  '따뜻한': ('warm', '温かい'),
  '하늘': ('sky', '空'),
  '숲': ('forest', '森'),
  '골목': ('alley', '路地'),
  '강가': ('riverside', '川辺'),
  '커피': ('coffee', 'コーヒー'),
};

/// 이달 요약의 `feature_labels`: 한국어 태그 → 화면 언어 이름.
/// 서버처럼 번역이 없거나 한국어 화면이면 한국어 태그를 그대로 준다.
Map<String, Map<String, String>> _featureLabels(
  Map<String, Map<String, int>> counts,
) => {
  for (final MapEntry(key: category, value: tags) in counts.entries)
    category: {
      for (final tag in tags.keys)
        tag: switch (_featureLabelNames[tag]) {
          (final en, final ja) => _t(tag, en, ja),
          null => tag,
        },
    },
};

/// 매칭 0번의 설명. 서버는 홈의 최근 매칭 제목에도 매칭 설명 문장을 그대로 준다.
String _matchExplanation() => _t(
  '저녁 어스름이 감싼 하늘을 두 사람 모두 바라봤어요.',
  'You both looked up at a sky wrapped in evening dusk.',
  '二人とも、夕暮れに包まれた空を見上げました。',
);

const _todayPreviewState = _TodayPreviewState.rejected;

Future<void> main() async {
  final previewMoments = _FakeMomentRepository();
  final previewHome = _FakeHomeRepository();

  await bootstrap(
    app: ProviderScope(
      overrides: [
        appInitialLocationProvider.overrideWithValue(
          _startAtSplash ? AppRoutes.splash : AppRoutes.moments,
        ),
        homeRepositoryProvider.overrideWithValue(previewHome),
        unreadNotificationCountProvider.overrideWithBuild(
          (ref, notifier) async => 0,
        ),
        momentRepositoryProvider.overrideWithValue(previewMoments),
        momentManagementRepositoryProvider.overrideWithValue(
          _FakeMomentManagementRepository(previewMoments, previewHome),
        ),
        matchRepositoryProvider.overrideWithValue(_FakeMatchRepository()),
        markMatchViewedProvider.overrideWithValue((_) async {
          previewHome.hasViewedRecentMatch = true;
        }),
        postcardRepositoryProvider.overrideWithValue(_FakePostcardRepository()),
        // 나 탭: 로그인 없이 달 카드와 기록 수를 확인한다.
        profileRepositoryProvider.overrideWithValue(_FakeProfileRepository()),
        // 계정 화면의 로그인 정보도 서버 없이 보여 준다.
        profileLoginProviderProvider.overrideWith(
          (ref) async => ProfileLoginProvider.kakao,
        ),
        // 홈의 종 아이콘으로 여는 알림 화면도 샘플로 보여 준다.
        notificationRepositoryProvider.overrideWithValue(
          _FakeNotificationRepository(),
        ),
        // 숨긴 항목·차단 목록·신고 내역은 서버를 직접 부르므로 샘플 응답으로 대신한다.
        // 로그인처럼 샘플이 없는 요청은 실제 서버로 보낸다(develop과 같다).
        dioProvider.overrideWith((ref) {
          final dio = Dio(
            BaseOptions(
              baseUrl: AppConfig.apiBaseUrl,
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 15),
              sendTimeout: const Duration(seconds: 30),
              headers: const {
                Headers.acceptHeader: Headers.jsonContentType,
                Headers.contentTypeHeader: Headers.jsonContentType,
              },
            ),
          );
          dio.interceptors
            ..add(_PreviewSafetyInterceptor())
            // 실제 빌드처럼 화면 언어를 서버에 알린다.
            ..add(LanguageInterceptor())
            ..add(
              AuthInterceptor(
                dio: dio,
                tokenStorage: ref.watch(tokenStorageProvider),
                tokenRefresher: ref.watch(tokenRefresherProvider),
              ),
            );
          ref.onDispose(() => dio.close(force: true));
          return dio;
        }),
        currentMonthMomentSummaryProvider.overrideWith(
          (ref) async => _fakeMonthSummary(_fakeMonthKey(0)),
        ),
        currentMonthMomentsProvider.overrideWith(
          (ref) async => _fakeMonthMoments(_fakeMonthKey(0)),
        ),
        monthMomentSummaryProvider.overrideWith(
          (ref, month) async => _fakeMonthSummary(month),
        ),
        monthMomentsProvider.overrideWith(
          (ref, month) async => _fakeMonthMoments(month),
        ),
      ],
      child: const DalmApp(),
    ),
  );
}

/// 나 탭의 개발용 프로필. 석 달 전에 가입한 것으로 둔다.
final class _FakeProfileRepository implements ProfileRepository {
  @override
  Future<ProfileOverview> getMyProfile() async {
    final now = DateTime.now();
    return ProfileOverview(
      id: 'preview-profile',
      nickname: '하린',
      createdAt: DateTime(now.year, now.month - 3, 9),
      photoCount: 48,
      matchCount: 9,
      receivedPostcardCount: 14,
    );
  }

  @override
  Future<void> withdrawMyAccount() async {}
}

/// 이번 달에서 [back]달 전의 'YYYY-MM'.
String _fakeMonthKey(int back) {
  final now = DateTime.now().toUtc().add(const Duration(hours: 9));
  final date = DateTime(now.year, now.month - back);
  return '${date.year}-${date.month.toString().padLeft(2, '0')}';
}

/// 달마다 다른 시선 요약. 두 달 전은 기록이 적은 달, 석 달 전은 빈 달이다.
MonthlyMomentSummary _fakeMonthSummary(String month) {
  if (month == _fakeMonthKey(1)) {
    return MonthlyMomentSummary(
      month: month,
      photoCount: 19,
      analyzedPhotoCount: 18,
      registrationHours: const {18: 7, 19: 5, 8: 3},
      featureCounts: _lastMonthFeatures,
      featureLabels: _featureLabels(_lastMonthFeatures),
    );
  }
  if (month == _fakeMonthKey(2)) {
    return MonthlyMomentSummary(
      month: month,
      photoCount: 2,
      analyzedPhotoCount: 2,
      registrationHours: const {13: 2},
      featureCounts: _twoMonthsAgoFeatures,
      featureLabels: _featureLabels(_twoMonthsAgoFeatures),
    );
  }
  if (month != _fakeMonthKey(0)) {
    return MonthlyMomentSummary(
      month: month,
      photoCount: 0,
      analyzedPhotoCount: 0,
      registrationHours: const {},
      featureCounts: const {},
    );
  }
  return MonthlyMomentSummary(
    month: month,
    photoCount: 12,
    analyzedPhotoCount: 12,
    registrationHours: const {16: 5, 17: 4, 9: 3},
    featureCounts: _thisMonthFeatures,
    // 서버는 요청 언어로 태그 표시 이름을 준다. 언어를 바꿔 가며 볼 수 있게 흉내 낸다.
    featureLabels: _featureLabels(_thisMonthFeatures),
  );
}

const _thisMonthFeatures = {
  'mood': {'차분한': 8, '따뜻한': 3},
  'scene': {'골목': 6, '강가': 4},
  'objects': {'커피': 2},
};
const _lastMonthFeatures = {
  'mood': {'그리운': 10, '차분한': 5},
  'scene': {'하늘': 9},
};
const _twoMonthsAgoFeatures = {
  'scene': {'숲': 2},
};

/// 달 카드 배경과 기록 달력에 쓸 그 달의 사진.
moments.MomentPage _fakeMonthMoments(String month) {
  final images = switch (month) {
    _ when month == _fakeMonthKey(0) => const [1060, 1011, 1018],
    _ when month == _fakeMonthKey(1) => const [1018, 1011],
    _ when month == _fakeMonthKey(2) => const [1011],
    _ => const <int>[],
  };
  final parts = month.split('-').map(int.parse).toList();
  return moments.MomentPage(
    hasNext: false,
    items: [
      for (final (index, image) in images.indexed)
        MomentSummary(
          photoId: 'preview-$month-$index',
          imageUrl: 'https://picsum.photos/id/$image/800/1000',
          status: MomentStatus.expired,
          registeredAt: DateTime(parts[0], parts[1], 3 + index * 4, 16),
        ),
    ],
  );
}

final class _FakeHomeRepository implements HomeRepository {
  bool hasViewedRecentMatch = false;
  @override
  Future<HomeOverview> getHomeOverview() async {
    // 로딩 상태도 잠깐 확인할 수 있도록 지연시킨다.
    await Future<void>.delayed(const Duration(milliseconds: 500));

    return HomeOverview(
      canRegister: _todayPreviewState == _TodayPreviewState.rejected,
      todayPhoto: _fakeTodayPhoto(),
      searchingMoments: [
        if (!_noSearching) ...[
          HomeSearchingMoment(
            id: 'preview-searching-photo-0',
            imageUrl: 'https://picsum.photos/id/1011/800/1000',
            aiTitle: _t('저녁빛이 드는 창가', 'Evening Light at the Window', '夕日の差す窓辺'),
            registeredAt: DateTime.utc(2026, 8, 3),
            searchExpiresAt: DateTime.utc(2026, 8, 10),
            remainingDays: 4,
          ),
          HomeSearchingMoment(
            id: 'preview-searching-photo-1',
            imageUrl: 'https://picsum.photos/id/1039/800/1000',
            aiTitle: _t('비 오는 골목의 우산', 'Umbrellas in a Rainy Alley', '雨の路地の傘'),
            registeredAt: DateTime.utc(2026, 8, 5),
            searchExpiresAt: DateTime.utc(2026, 8, 12),
            remainingDays: 6,
          ),
        ],
      ],
      recentMatch: _showRecentMatch && !hasViewedRecentMatch
          ? HomeRecentMatch(
              matchId: 'preview-match-0',
              myPhotoId: 'fake-my-photo-1',
              myImageUrl: 'https://picsum.photos/id/1060/800/1000',
              partnerImageUrl: 'https://picsum.photos/id/1040/800/1000',
              aiTitle: _matchExplanation(),
              matchedAt: DateTime.now().subtract(const Duration(days: 3)),
            )
          : null,
      unviewedMatchCount: _showRecentMatch && !hasViewedRecentMatch ? 1 : 0,
    );
  }
}

HomeTodayPhoto _fakeTodayPhoto() {
  final now = DateTime.now();

  return switch (_todayPreviewState) {
    _TodayPreviewState.validating => HomeTodayPhoto(
      id: 'fake-today-photo-1',
      imageUrl: 'https://picsum.photos/id/1060/800/1000',
      status: HomeTodayPhotoStatus.validating,
      registeredAt: now.subtract(const Duration(minutes: 1)),
    ),
    _TodayPreviewState.rejected => HomeTodayPhoto(
      id: 'fake-today-photo-1',
      imageUrl: 'https://picsum.photos/id/1060/800/1000',
      status: HomeTodayPhotoStatus.rejected,
      registeredAt: now.subtract(const Duration(minutes: 2)),
      rejectionCode: 'TOO_DARK',
      // 서버는 거절 사유를 요청 언어로 준다(DALM-Backend app/i18n.py의 TOO_DARK).
      rejectionMessage: _t(
        '사진이 너무 어둡습니다.',
        'The photo is too dark.',
        '写真が暗すぎます。',
      ),
    ),
    _TodayPreviewState.searching => HomeTodayPhoto(
      id: 'fake-today-photo-1',
      imageUrl: 'https://picsum.photos/id/1060/800/1000',
      status: HomeTodayPhotoStatus.searching,
      registeredAt: now.subtract(const Duration(hours: 2)),
      aiTitle: _t('물빛에 잠긴 오후', 'An Afternoon Steeped in Blue', '水色に沈む午後'),
      searchExpiresAt: now.add(const Duration(days: 7)),
      remainingDays: 7,
    ),
    _TodayPreviewState.matched => HomeTodayPhoto(
      id: 'fake-today-photo-1',
      imageUrl: 'https://picsum.photos/id/1060/800/1000',
      status: HomeTodayPhotoStatus.matched,
      registeredAt: now.subtract(const Duration(hours: 2)),
      aiTitle: _t('호박빛 잔 하나', 'A Single Amber Glass', '琥珀色のグラス'),
      match: HomeTodayMatch(
        matchId: 'preview-match-0',
        partnerImageUrl: 'https://picsum.photos/id/1040/800/1000',
        matchedAt: now,
      ),
    ),
  };
}

/// 순간들 화면의 카드 및 빈 목록을 확인하는 개발용 데이터.
final class _FakeMomentRepository implements MomentRepository {
  final deletedPhotoIds = <String>{};
  @override
  Future<moments.MomentPage> getMoments({
    required MomentStatus status,
    String? month,
    String? cursor,
    int size = 20,
  }) async {
    bool visible(MomentSummary item) {
      final date = item.registeredAt.toUtc().add(const Duration(hours: 9));
      final key = '${date.year}-${date.month.toString().padLeft(2, '0')}';
      return !deletedPhotoIds.contains(item.photoId) &&
          (month == null || key == month);
    }

    if (status == MomentStatus.searching) {
      final now = DateTime.now();
      final titles = [
        _t('비가 그친 골목의 빛', 'Light in the Alley After Rain', '雨上がりの路地の光'),
        _t('창가에 머문 오후', 'Afternoon Lingering by the Window', '窓辺にとどまる午後'),
        _t('저녁 하늘의 색', 'Colors of the Evening Sky', '夕空の色'),
      ];
      const images = [1011, 1060, 1018];
      return moments.MomentPage(
        hasNext: false,
        items: List.generate(3, (index) {
          final registeredAt = now.subtract(Duration(days: 3 - index));
          return MomentSummary(
            photoId: 'preview-searching-photo-$index',
            imageUrl: 'https://picsum.photos/id/${images[index]}/800/1000',
            aiTitle: titles[index],
            status: MomentStatus.searching,
            registeredAt: registeredAt,
            searchExpiresAt: registeredAt.add(const Duration(days: 7)),
            remainingDays: 4 + index,
          );
        }).where(visible).toList(),
      );
    }
    if (status == MomentStatus.expired) {
      final now = DateTime.now();
      final titles = [
        _t('저녁 하늘을 올려다본 순간', 'Looking Up at the Evening Sky', '夕空を見上げた瞬間'),
        _t('창가에 오래 머물던 아침', 'A Long Morning by the Window', '窓辺で過ごした朝'),
        _t(
          '비가 그친 골목의 붉은 빛',
          'Red Light in the Alley After Rain',
          '雨上がりの路地の赤い光',
        ),
      ];
      const images = [1018, 1060, 1011];
      return moments.MomentPage(
        hasNext: false,
        items: List.generate(3, (index) {
          final registeredAt = now.subtract(Duration(days: 8 + index * 2));
          return MomentSummary(
            photoId: 'preview-expired-photo-$index',
            imageUrl: 'https://picsum.photos/id/${images[index]}/400/600',
            aiTitle: titles[index],
            status: MomentStatus.expired,
            registeredAt: registeredAt,
            searchExpiresAt: registeredAt.add(const Duration(days: 7)),
          );
        }).where(visible).toList(),
      );
    }
    if (status == MomentStatus.hidden) {
      final now = DateTime.now();
      final titles = [
        _t('안개 낀 아침의 강가', 'A Misty Morning Riverside', '霧の朝の川辺'),
        _t('불 켜진 골목의 저녁', 'Evening in a Lit Alley', '灯りのともる路地の夕暮れ'),
      ];
      const images = [1039, 1011];
      return moments.MomentPage(
        hasNext: false,
        items: List.generate(2, (index) {
          final registeredAt = now.subtract(Duration(days: 4 + index * 3));
          return MomentSummary(
            photoId: 'preview-hidden-photo-$index',
            imageUrl: 'https://picsum.photos/id/${images[index]}/400/500',
            aiTitle: titles[index],
            status: MomentStatus.hidden,
            registeredAt: registeredAt,
            matchId: 'preview-hidden-match-$index',
            matchedAt: registeredAt.add(const Duration(hours: 5)),
          );
        }).where(visible).toList(),
      );
    }
    if (status != MomentStatus.matched) {
      return const moments.MomentPage(items: [], hasNext: false);
    }
    final now = DateTime.now();
    final titles = [
      _t('같은 방향을 바라본 두 장면', 'Two Scenes Facing the Same Way', '同じ方向を見つめた二つの場面'),
      _t(
        '비가 그친 뒤 같은 빛을 본 순간',
        'The Same Light After the Rain',
        '雨上がりに同じ光を見た瞬間',
      ),
      _t('서로 다른 창가에 머문 햇빛', 'Sunlight on Different Windows', '別々の窓辺の陽だまり'),
      _t('닮은 하늘 아래 남긴 하루', 'A Day Under a Similar Sky', '似た空の下の一日'),
    ];
    const images = [1060, 1011, 1039, 1018];
    const days = [0, 3, 5, 6];
    return moments.MomentPage(
      hasNext: false,
      items: List.generate(
        titles.length,
        (index) => MomentSummary(
          photoId: 'preview-photo-$index',
          matchId: 'preview-match-$index',
          imageUrl: 'https://picsum.photos/id/${images[index]}/400/600',
          aiTitle: titles[index],
          status: MomentStatus.matched,
          registeredAt: now.subtract(Duration(days: days[index] + 1)),
          matchedAt: now.subtract(Duration(days: days[index])),
          postcardStatus: switch (index) {
            0 => MomentPostcardStatus.notSent,
            1 => MomentPostcardStatus.waiting,
            2 => MomentPostcardStatus.sent,
            _ => null,
          },
        ),
      ).where(visible).toList(),
    );
  }
}

/// 상세 API의 네 가지 발송 권한을 확인하는 개발용 데이터.
final class _FakeMatchRepository implements MatchRepository {
  @override
  Future<MatchDetail> getMatchDetail(String matchId) async {
    final index = int.tryParse(matchId.replaceFirst('preview-match-', ''));
    if (index == null || index < 0 || index > 3) throw StateError('매칭 없음');
    return MatchDetail.preview(
      id: matchId,
      myPhotoId: 'preview-photo-$index',
      myImageUrl:
          'https://picsum.photos/id/${[1060, 1011, 1039, 1018][index]}/800/1200',
      partnerImageUrl: 'https://picsum.photos/id/1040/800/1200',
      similarityScores: const {
        'scene': .87,
        'object_action': .63,
        'composition': .20,
        'color': .09,
        'mood': .91,
      },
      explanation: _matchExplanation(),
      matchedAt: DateTime.now().subtract(Duration(days: index)),
      postcardPermission: PostcardPermission.values[index],
      // 엽서 번역 안내: 0번은 일본어, 1번은 영어 사용자와 매칭된 것으로 둔다.
      partnerLanguage: const ['ja', 'en', 'ko', 'ko'][index],
    );
  }
}

final class _FakeMomentManagementRepository
    implements MomentManagementRepository {
  _FakeMomentManagementRepository(this.moments, this.home);
  final _FakeMomentRepository moments;
  final _FakeHomeRepository home;
  SearchNotificationSettings settings = const SearchNotificationSettings(
    matchEnabled: true,
    searchExpiredEnabled: true,
  );
  @override
  Future<SearchNotificationSettings> getSearchNotifications() async => settings;
  @override
  Future<SearchNotificationSettings> setSearchNotifications(
    bool enabled,
  ) async {
    settings = SearchNotificationSettings(
      matchEnabled: enabled,
      searchExpiredEnabled: enabled,
    );
    return settings;
  }

  @override
  Future<SearchNotificationSettings> setNotificationSetting(
    NotificationSetting setting,
    bool enabled,
  ) async {
    settings = switch (setting) {
      NotificationSetting.dailyRecord => settings.copyWith(
        validationEnabled: enabled,
      ),
      NotificationSetting.match => settings.copyWith(matchEnabled: enabled),
      NotificationSetting.postcard => settings.copyWith(
        postcardEnabled: enabled,
      ),
      NotificationSetting.searchExpired => settings.copyWith(
        searchExpiredEnabled: enabled,
      ),
    };
    return settings;
  }

  @override
  Future<void> deletePhoto(String photoId) async {
    moments.deletedPhotoIds.add(photoId);
  }

  @override
  Future<bool> canRegisterToday() async =>
      (await home.getHomeOverview()).canRegister;
}

final class _FakePostcardRepository implements PostcardRepository {
  final _readIds = <String>{'received-2'};
  final _previewTime = DateTime.now();
  // received-2는 처음에 번역 중으로 오고, 상세를 한 번 다시 받으면 번역이 온다.
  var _received2Checked = false;

  @override
  Future<PostcardPage> list(
    PostcardFolder folder, {
    String? cursor,
    String? matchId,
  }) async {
    if (_emptyPostcards) return const PostcardPage(items: []);
    final ids = switch (folder) {
      PostcardFolder.received => ['received-1', 'received-2'],
      PostcardFolder.sent => ['sent-1'],
    };
    return PostcardPage(items: ids.map(_postcard).toList());
  }

  @override
  Future<Postcard> detail(String id) async {
    if (id == 'received-2') _received2Checked = true;
    return _postcard(id);
  }

  @override
  Future<Postcard> markRead(String id) async {
    _readIds.add(id);
    return _postcard(id);
  }

  Postcard _postcard(String id) {
    final sent = id == 'sent-1';
    final older = id == 'received-2';
    // 받은 엽서는 일본어(received-1)·영어(received-2) 사용자가 쓴 것으로 두고,
    // 화면 언어로 된 번역을 서버처럼 붙인다.
    final language = DalmL10n.current.localeName;
    final source = sent ? null : (older ? 'en' : 'ja');
    final translations = older
        ? const {
            'ko': '사진 속 고요한 오후가 오래 기억에 남았어요.',
            'ja': '写真の静かな午後が、ずっと心に残りました。',
          }
        : const {
            'ko': '당신이 남긴 장면 덕분에 비가 갠 골목의 빛을 다시 떠올렸어요.',
            'en': 'Thanks to the scene you shared, I remembered the light in the alley after the rain.',
          };
    final needed = source != null && source != language;
    final pending = needed && older && !_received2Checked;
    return Postcard(
      id: id,
      matchId: older ? 'preview-match-1' : 'preview-match-0',
      // 닉네임은 가입한 언어로 정해져 번역되지 않는다. 상대 닉네임도 그 사람 언어로 둔다
      // (매칭 0번은 일본어, 1번은 영어 사용자).
      sender: sent ? '하린' : (older ? 'Dusk Wren' : '夕焼けの旅人'),
      receiver: sent ? '夕焼けの旅人' : '하린',
      content: sent
          ? '서로 다른 곳에서 같은 빛을 보고 있었다는 게 신기했어요.'
          : older
          ? 'The quiet afternoon in your photo stayed with me for a long time.'
          : 'あなたが残した場面のおかげで、雨上がりの路地の光を思い出しました。',
      isRead: _readIds.contains(id),
      sentAt: _previewTime.subtract(switch (id) {
        'sent-1' => const Duration(days: 1),
        'received-2' => const Duration(days: 2),
        _ => const Duration(hours: 1),
      }),
      thumbnailUrl: 'https://picsum.photos/id/${sent ? 1060 : 1040}/400/500',
      sourceLanguage: source ?? 'ko',
      translatedContent: needed && !pending ? translations[language] : null,
      translationStatus: !needed
          ? PostcardTranslationStatus.notNeeded
          : pending
          ? PostcardTranslationStatus.pending
          : PostcardTranslationStatus.completed,
    );
  }
}

/// 서버를 직접 부르는 안전 화면(숨긴 엽서, 차단 목록, 신고 내역)에 샘플을 돌려준다.
/// 로그인 같은 그 밖의 요청은 그대로 실제 서버로 보낸다.
final class _PreviewSafetyInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final data = _sample(options);
    if (data == null) {
      handler.next(options);
      return;
    }
    handler.resolve(
      Response<Map<String, dynamic>>(
        requestOptions: options,
        statusCode: options.method == 'POST' ? 201 : 200,
        data: {'data': data},
      ),
    );
  }

  Map<String, dynamic>? _sample(RequestOptions options) {
    final now = DateTime.now();
    String ago(int days) =>
        now.subtract(Duration(days: days)).toIso8601String();
    final path = options.path;

    if (path == 'blocks') {
      return {
        'has_next': false,
        'items': [
          {
            'blocked_at': ago(2),
            'user': {'id': 'preview-blocked-0', 'nickname': '노을빛여행자27'},
          },
          {
            'blocked_at': ago(19),
            'user': {'id': 'preview-blocked-1', 'nickname': 'Moss Poet'},
          },
        ],
      };
    }

    final reports = [
      {
        'id': 'a41c-preview-0',
        'target_type': 'PHOTO',
        'target_id': 'preview-photo-0',
        'reason_code': 'INAPPROPRIATE_PHOTO',
        'status': 'RECEIVED',
        'created_at': ago(1),
      },
      {
        'id': 'b7f2-preview-1',
        'target_type': 'POSTCARD',
        'target_id': 'preview-postcard-1',
        'reason_code': 'ADVERTISEMENT',
        'status': 'RESOLVED',
        'created_at': ago(9),
      },
      {
        'id': 'c903-preview-2',
        'target_type': 'PHOTO',
        'target_id': 'preview-photo-2',
        'reason_code': 'IMPERSONATION',
        'status': 'NO_VIOLATION',
        'created_at': ago(24),
      },
    ];
    if (path == 'reports' && options.method == 'POST') {
      // 신고 접수: 보낸 내용을 그대로 접수된 것으로 돌려준다.
      final body = Map<String, dynamic>.from(options.data as Map);
      return {
        'id': 'd5e8-preview-new',
        'target_type': body['target_type'],
        'target_id': body['target_id'],
        'reason_code': body['reason_code'],
        'status': 'RECEIVED',
        'created_at': now.toIso8601String(),
      };
    }
    if (path == 'reports') return {'has_next': false, 'items': reports};
    if (path.startsWith('reports/')) {
      final id = Uri.decodeComponent(path.substring('reports/'.length));
      for (final report in reports) {
        if (report['id'] == id) return report;
      }
      return null;
    }

    if (options.method == 'GET' && options.queryParameters['hidden'] == true) {
      if (path == 'postcards/received') {
        return {
          'has_next': false,
          'items': [
            {
              'id': 'preview-hidden-postcard-0',
              'match_id': 'preview-match-1',
              'sender': {'nickname': 'Dusk Wren'},
              'receiver': {'nickname': '하린'},
              'content': 'We were looking at the same sky at the same time.',
              'source_language': 'en',
              'translation_status': _t('COMPLETED', 'NOT_NEEDED', 'COMPLETED'),
              'translated_content': _t(
                '같은 시간에 같은 하늘을 보고 있었네요.',
                '',
                '同じ時間に、同じ空を見上げていたんですね。',
              ),
              'is_read': true,
              'sent_at': ago(6),
              'moment_thumbnail_url': 'https://picsum.photos/id/1040/400/500',
            },
          ],
        };
      }
      if (path == 'postcards/sent') return {'has_next': false, 'items': []};
    }
    return null;
  }
}

/// 알림 샘플. 제목과 본문은 서버의 알림 문구(DALM-Backend app/notifications.py의 TEMPLATES,
/// app/i18n.py의 NOTIFICATION_TEXTS)와 같다. 부를 때마다 화면 언어로 다시 만든다.
final class _FakeNotificationRepository implements NotificationRepository {
  final _createdAt = DateTime.now();
  final _readIds = <String>{};
  final _deletedIds = <String>{};

  List<AppNotification> get _items {
    AppNotification item(
      String id,
      String type,
      String title,
      String message,
      Duration ago, {
      bool isRead = true,
      String? targetId,
      String? my,
      String? partner,
    }) => AppNotification(
      id: id,
      type: type,
      title: title,
      message: message,
      targetType: null,
      targetId: targetId,
      isRead: isRead || _readIds.contains(id),
      createdAt: _createdAt.subtract(ago),
      myImageUrl: my == null ? null : 'https://picsum.photos/id/$my/400/400',
      partnerImageUrl: partner == null
          ? null
          : 'https://picsum.photos/id/$partner/400/400',
    );

    return [
      item(
        'preview-noti-0',
        'POSTCARD_RECEIVED',
        _t('엽서가 도착했어요', 'A postcard arrived', 'ポストカードが届きました'),
        _t(
          '평행한 순간으로부터 온 메시지를 확인해보세요.',
          'Read the message from your parallel moment.',
          '平行な瞬間から届いたメッセージを確かめてみましょう。',
        ),
        const Duration(minutes: 12),
        isRead: false,
        targetId: 'received-1',
        my: '1060',
        partner: '1040',
      ),
      item(
        'preview-noti-1',
        'MATCHED',
        _t('닮은 순간을 발견했어요', 'We found a matching moment', '似た瞬間が見つかりました'),
        _t(
          '당신과 나란한 순간을 확인해보세요.',
          'See the moment that runs alongside yours.',
          'あなたと並んだ瞬間を確かめてみましょう。',
        ),
        const Duration(hours: 3),
        isRead: false,
        targetId: 'preview-match-0',
        my: '1011',
        partner: '1039',
      ),
      item(
        'preview-noti-2',
        'VALIDATION_PASSED',
        _t('탐색을 시작했어요', 'Search started', '探索を始めました'),
        _t(
          '오늘의 순간이 닮은 장면을 찾고 있어요.',
          'Your moment is looking for a scene like it.',
          '今日の瞬間が似た場面を探しています。',
        ),
        const Duration(days: 1, hours: 2),
        my: '1015',
      ),
      item(
        'preview-noti-3',
        'SEARCH_EXPIRED',
        _t('탐색이 끝났어요', 'Search ended', '探索が終わりました'),
        _t(
          '7일간의 순간 탐색이 종료되었습니다.',
          'The 7-day search for your moment has ended.',
          '7日間の瞬間の探索が終了しました。',
        ),
        const Duration(days: 4),
        my: '1043',
      ),
      item(
        'preview-noti-4',
        'SYSTEM',
        _t('신고 검토가 완료됐어요', 'Report review complete', '通報の確認が完了しました'),
        _t(
          '신고 내역에서 처리 결과를 확인해 주세요.',
          'Check the result in your report history.',
          '通報履歴で処理結果を確認してください。',
        ),
        const Duration(days: 9),
      ),
    ].where((item) => !_deletedIds.contains(item.id)).toList();
  }

  @override
  Future<NotificationPage> getNotifications({
    bool unreadOnly = false,
    int size = 20,
    String? cursor,
  }) async {
    final items = _items;
    return NotificationPage(
      items: [
        for (final item in items)
          if (!unreadOnly || !item.isRead) item,
      ],
      unreadCount: items.where((item) => !item.isRead).length,
      nextCursor: null,
      hasNext: false,
    );
  }

  @override
  Future<AppNotification> markAsRead(String notificationId) async {
    _readIds.add(notificationId);
    return _items.firstWhere((item) => item.id == notificationId);
  }

  @override
  Future<void> markAllAsRead() async {
    _readIds.addAll(_items.map((item) => item.id));
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    _deletedIds.add(notificationId);
  }
}
