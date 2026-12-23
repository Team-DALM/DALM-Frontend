import 'dart:convert';
import 'dart:io';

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
import 'core/network/retry_policy.dart';
import 'core/storage/token_storage_provider.dart';
import 'dev/preview_photos.dart';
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
import 'features/postcard/data/providers/postcard_data_providers.dart'
    as compose;
import 'features/postcard/domain/entities/postcard.dart' as sent;
import 'features/postcard/domain/postcard_repository.dart';
import 'features/postcard/domain/repositories/postcard_repository.dart'
    as compose;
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

enum _TodayPreviewState { none, validating, rejected, searching, matched }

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
  '낭만적인': ('romantic', 'ロマンチック'),
  '즐거운': ('cheerful', '楽しい'),
  '그리운': ('nostalgic', '懐かしい'),
  '차분한': ('calm', '穏やか'),
  '밤': ('night', '夜'),
  '하늘': ('sky', '空'),
  '숲': ('forest', '森'),
  '꽃': ('flower', '花'),
  '건물': ('building', '建物'),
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

/// 샘플 사진을 내주는 앱 안 로컬 서버 주소. [main]에서 정한다.
late final String _photoBase;

/// 샘플 사진(`tool/preview_photos/`)을 앱 안의 로컬 주소로 내준다.
///
/// 앱은 사진을 주소로만 받으므로(서버 사진과 같은 길), 개발용 사진도 주소가 있어야 한다.
/// 외부 사진 서비스 대신 넣어 둔 사진을 쓰면 인터넷 없이도 늘 같은 화면이 나온다.
/// 사진은 assets가 아니라 Dart 코드([previewPhotoBase64])로 들고 있어서,
/// 이 파일을 불러오지 않는 출시 빌드(`lib/main.dart`)에는 들어가지 않는다.
Future<void> _startPreviewPhotoServer() async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  _photoBase = 'http://${server.address.address}:${server.port}';
  final decoded = <String, List<int>>{};
  server.listen((request) async {
    final response = request.response;
    final name = request.uri.pathSegments.last.replaceAll('.jpg', '');
    final encoded = previewPhotoBase64[name];
    if (encoded == null) {
      response.statusCode = HttpStatus.notFound;
    } else {
      response
        ..headers.contentType = ContentType('image', 'jpeg')
        ..add(decoded.putIfAbsent(name, () => base64Decode(encoded)));
    }
    await response.close();
  });
}

/// 개발용 샘플 사진과, 서버가 주는 사진 제목(ai_title)의 언어별 문구.
enum _Photo {
  fireworksRooftop(
    'fireworks_rooftop',
    '지붕 위로 번진 불꽃',
    'Fireworks Over the Roof',
    '屋根の上の花火',
  ),
  palacePondNight(
    'palace_pond_night',
    '불빛에 잠긴 연못가 누각',
    'Pavilion by the Pond',
    '池辺に灯る楼閣',
  ),
  twinWaterfalls(
    'twin_waterfalls',
    '숲속의 두 갈래 폭포',
    'Twin Forest Falls',
    '森の二筋の滝',
  ),
  castleSunset('castle_sunset', '노을 앞에 선 성', 'Castle at Sunset', '夕焼けのお城'),
  castleFireworks(
    'castle_fireworks',
    '성 위로 쏟아진 불꽃',
    'Fireworks Over the Castle',
    'お城に降る花火',
  ),
  violetTowerNight(
    'violet_tower_night',
    '보랏빛으로 빛나는 탑',
    'Tower in Violet Light',
    '紫に灯る塔',
  ),
  palmResort('palm_resort', '야자수 아래 흐린 오후', 'Cloudy Palms', 'ヤシの木と曇り空'),
  hilltopSunset(
    'hilltop_sunset',
    '오름에서 본 분홍빛 노을',
    'Pink Sunset from the Hill',
    '丘から見た桃色の夕焼け',
  ),
  stoneWallGarden(
    'stone_wall_garden',
    '돌담 틈의 작은 정원',
    'A Little Garden in the Stone Wall',
    '石垣の小さな庭',
  ),
  silverGrass(
    'silver_grass',
    '바람에 눕는 억새',
    'Silver Grass in the Wind',
    '風になびくススキ',
  );

  const _Photo(this.file, this.ko, this.en, this.ja);

  final String file;
  final String ko;
  final String en;
  final String ja;

  String get url => '$_photoBase/$file.jpg';
  String get title => _t(ko, en, ja);
}

/// 매칭 네 개. 닮은 장면끼리 짝을 지었다.
/// 0번은 일본어, 1번은 영어 사용자와 매칭돼 엽서 번역을 볼 수 있다.
/// 0·1번은 상대 엽서를 받아 내가 답장할 차례다.
final _previewMatches = [
  (
    my: _Photo.fireworksRooftop,
    partner: _Photo.castleFireworks,
    partnerLanguage: 'ja',
    permission: PostcardPermission.canSend,
    postcardStatus: MomentPostcardStatus.received,
  ),
  (
    my: _Photo.hilltopSunset,
    partner: _Photo.castleSunset,
    partnerLanguage: 'en',
    permission: PostcardPermission.canSend,
    postcardStatus: MomentPostcardStatus.receivedRead,
  ),
  (
    my: _Photo.palacePondNight,
    partner: _Photo.violetTowerNight,
    partnerLanguage: 'ko',
    permission: PostcardPermission.waitingForReply,
    postcardStatus: MomentPostcardStatus.sent,
  ),
  (
    my: _Photo.silverGrass,
    partner: _Photo.palmResort,
    partnerLanguage: 'ko',
    permission: PostcardPermission.blocked,
    postcardStatus: MomentPostcardStatus.blocked,
  ),
];

/// 매칭 설명. 서버는 홈의 최근 매칭 제목에도 매칭 설명 문장을 그대로 준다.
String _matchExplanation(int index) => switch (index) {
  0 => _t(
    '두 사람 모두 밤하늘에 번지는 불꽃을 올려다봤어요.',
    'You both looked up at fireworks spreading across the night sky.',
    '二人とも、夜空に広がる花火を見上げました。',
  ),
  1 => _t(
    '하루가 저무는 분홍빛 하늘을 두 사람이 함께 담았어요.',
    'You both captured a pink sky as the day came to an end.',
    '一日の終わりの桃色の空を、二人とも写しました。',
  ),
  2 => _t(
    '어둠 속에서 불빛으로 빛나는 건축물을 바라봤어요.',
    'You both found a building glowing with light in the dark.',
    '暗闇に灯りで浮かぶ建物を、二人とも見つめました。',
  ),
  _ => _t(
    '바람이 지나가는 흐린 하늘 아래에 서 있었어요.',
    'You both stood under a cloudy sky as the wind passed by.',
    '風が通り抜ける曇り空の下に、二人とも立っていました。',
  ),
};

/// 내 닉네임. 닉네임은 가입한 언어로 정해지므로, 화면 언어로 가입한 사람처럼 둔다.
String _myNickname() => _t('하린', 'Dawn Reader', '朝霧の写真家');

/// 홈의 오늘 사진 상태. `--dart-define=DALM_PREVIEW_TODAY=none`이면 아직 올리지
/// 않은 상태(올리브 그림과 '오늘 사진 올리기')를 본다. 값은 [_TodayPreviewState] 이름.
final _todayPreviewState = _TodayPreviewState.values.byName(
  const String.fromEnvironment('DALM_PREVIEW_TODAY', defaultValue: 'rejected'),
);

Future<void> main() async {
  await _startPreviewPhotoServer();
  final previewMoments = _FakeMomentRepository();
  final previewHome = _FakeHomeRepository();
  final previewMatches = _FakeMatchRepository();
  final previewPostcards = _FakePostcardRepository();

  await bootstrap(
    app: ProviderScope(
      retry: dalmRetry,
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
        matchRepositoryProvider.overrideWithValue(previewMatches),
        markMatchViewedProvider.overrideWithValue((_) async {
          previewHome.hasViewedRecentMatch = true;
        }),
        postcardRepositoryProvider.overrideWithValue(previewPostcards),
        // 엽서를 쓰고 보내면 서버 없이 대화에 바로 더한다.
        compose.postcardRepositoryProvider.overrideWithValue(
          _FakePostcardComposer(previewPostcards, previewMatches),
        ),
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
      nickname: _myNickname(),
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
  'mood': {'낭만적인': 8, '즐거운': 3},
  'scene': {'밤': 6, '하늘': 4},
  'objects': {'건물': 3, '꽃': 2},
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
  if (month == _fakeMonthKey(0)) return _fakeThisMonthMoments();
  final images = switch (month) {
    _ when month == _fakeMonthKey(1) => const [
      _Photo.hilltopSunset,
      _Photo.silverGrass,
    ],
    _ when month == _fakeMonthKey(2) => const [_Photo.twinWaterfalls],
    _ => const <_Photo>[],
  };
  final parts = month.split('-').map(int.parse).toList();
  return moments.MomentPage(
    hasNext: false,
    items: [
      for (final (index, image) in images.indexed)
        MomentSummary(
          photoId: 'preview-$month-$index',
          imageUrl: image.url,
          status: MomentStatus.expired,
          registeredAt: DateTime(parts[0], parts[1], 3 + index * 4, 16),
        ),
    ],
  );
}

/// 이번 달은 요약의 12장에 맞춰 날과 시간을 흩어 둔다(시선의 '자주 올린 때').
moments.MomentPage _fakeThisMonthMoments() {
  const times = [
    (1, 16),
    (3, 9),
    (5, 16),
    (6, 17),
    (9, 16),
    (10, 17),
    (12, 17),
    (13, 9),
    (15, 20),
    (19, 16),
    (21, 8),
    (22, 16),
  ];
  final now = DateTime.now();
  return moments.MomentPage(
    hasNext: false,
    items: [
      for (final (index, (day, hour)) in times.indexed)
        if (day <= now.day)
          MomentSummary(
            photoId: 'preview-this-month-$index',
            imageUrl: _Photo.values[index % _Photo.values.length].url,
            status: index % 4 == 1
                ? MomentStatus.matched
                : MomentStatus.expired,
            registeredAt: DateTime(now.year, now.month, day, hour),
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
      canRegister: switch (_todayPreviewState) {
        _TodayPreviewState.none || _TodayPreviewState.rejected => true,
        _ => false,
      },
      todayPhoto: _fakeTodayPhoto(),
      searchingMoments: [
        if (!_noSearching) ...[
          HomeSearchingMoment(
            id: 'preview-searching-photo-0',
            imageUrl: _Photo.stoneWallGarden.url,
            aiTitle: _Photo.stoneWallGarden.title,
            registeredAt: DateTime.utc(2026, 8, 3),
            searchExpiresAt: DateTime.utc(2026, 8, 10),
            remainingDays: 4,
          ),
          HomeSearchingMoment(
            id: 'preview-searching-photo-1',
            imageUrl: _Photo.twinWaterfalls.url,
            aiTitle: _Photo.twinWaterfalls.title,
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
              myImageUrl: _previewMatches[0].my.url,
              partnerImageUrl: _previewMatches[0].partner.url,
              aiTitle: _matchExplanation(0),
              matchedAt: DateTime.now().subtract(const Duration(days: 3)),
            )
          : null,
      unviewedMatchCount: _showRecentMatch && !hasViewedRecentMatch ? 1 : 0,
    );
  }
}

HomeTodayPhoto? _fakeTodayPhoto() {
  final now = DateTime.now();

  return switch (_todayPreviewState) {
    _TodayPreviewState.none => null,
    _TodayPreviewState.validating => HomeTodayPhoto(
      id: 'fake-today-photo-1',
      imageUrl: _Photo.fireworksRooftop.url,
      status: HomeTodayPhotoStatus.validating,
      registeredAt: now.subtract(const Duration(minutes: 1)),
    ),
    _TodayPreviewState.rejected => HomeTodayPhoto(
      id: 'fake-today-photo-1',
      // 어두운 밤 사진이라 거절된 것으로 둔다.
      imageUrl: _Photo.violetTowerNight.url,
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
      imageUrl: _Photo.fireworksRooftop.url,
      status: HomeTodayPhotoStatus.searching,
      registeredAt: now.subtract(const Duration(hours: 2)),
      aiTitle: _Photo.fireworksRooftop.title,
      searchExpiresAt: now.add(const Duration(days: 7)),
      remainingDays: 7,
    ),
    _TodayPreviewState.matched => HomeTodayPhoto(
      id: 'fake-today-photo-1',
      imageUrl: _Photo.fireworksRooftop.url,
      status: HomeTodayPhotoStatus.matched,
      registeredAt: now.subtract(const Duration(hours: 2)),
      aiTitle: _Photo.fireworksRooftop.title,
      match: HomeTodayMatch(
        matchId: 'preview-match-0',
        partnerImageUrl: _Photo.castleFireworks.url,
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
      const photos = [_Photo.stoneWallGarden, _Photo.twinWaterfalls];
      return moments.MomentPage(
        hasNext: false,
        items: List.generate(photos.length, (index) {
          final registeredAt = now.subtract(Duration(days: 3 - index));
          return MomentSummary(
            photoId: 'preview-searching-photo-$index',
            imageUrl: photos[index].url,
            aiTitle: photos[index].title,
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
      const photos = [
        _Photo.palmResort,
        _Photo.violetTowerNight,
        _Photo.castleSunset,
      ];
      return moments.MomentPage(
        hasNext: false,
        items: List.generate(photos.length, (index) {
          final registeredAt = now.subtract(Duration(days: 8 + index * 2));
          return MomentSummary(
            photoId: 'preview-expired-photo-$index',
            imageUrl: photos[index].url,
            aiTitle: photos[index].title,
            status: MomentStatus.expired,
            registeredAt: registeredAt,
            searchExpiresAt: registeredAt.add(const Duration(days: 7)),
          );
        }).where(visible).toList(),
      );
    }
    if (status == MomentStatus.hidden) {
      final now = DateTime.now();
      const photos = [_Photo.castleFireworks, _Photo.twinWaterfalls];
      return moments.MomentPage(
        hasNext: false,
        items: List.generate(photos.length, (index) {
          final registeredAt = now.subtract(Duration(days: 4 + index * 3));
          return MomentSummary(
            photoId: 'preview-hidden-photo-$index',
            imageUrl: photos[index].url,
            aiTitle: photos[index].title,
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
    const days = [0, 3, 5, 6];
    return moments.MomentPage(
      hasNext: false,
      items: [
        for (final (index, match) in _previewMatches.indexed)
          MomentSummary(
            photoId: 'preview-photo-$index',
            matchId: 'preview-match-$index',
            imageUrl: match.my.url,
            aiTitle: match.my.title,
            status: MomentStatus.matched,
            registeredAt: now.subtract(Duration(days: days[index] + 1)),
            matchedAt: now.subtract(Duration(days: days[index])),
            postcardStatus: match.postcardStatus,
          ),
      ].where(visible).toList(),
    );
  }
}

/// 매칭 상세. 발송 권한은 답장할 차례(0·1번), 답장 기다림(2번), 차단(3번)을 보여 준다.
final class _FakeMatchRepository implements MatchRepository {
  /// 이번 실행에서 엽서를 보낸 매칭. 이제 답장을 기다린다.
  final sentTo = <String>{};

  @override
  Future<MatchDetail> getMatchDetail(String matchId) async {
    final index = int.tryParse(matchId.replaceFirst('preview-match-', ''));
    if (index == null || index < 0 || index >= _previewMatches.length) {
      throw StateError('매칭 없음');
    }
    final match = _previewMatches[index];
    return MatchDetail.preview(
      id: matchId,
      myPhotoId: 'preview-photo-$index',
      myImageUrl: match.my.url,
      partnerImageUrl: match.partner.url,
      similarityScores: const {
        'scene': .87,
        'object_action': .63,
        'composition': .20,
        'color': .09,
        'mood': .91,
      },
      explanation: _matchExplanation(index),
      matchedAt: DateTime.now().subtract(Duration(days: index)),
      postcardPermission: sentTo.contains(matchId)
          ? PostcardPermission.waitingForReply
          : match.permission,
      partnerLanguage: match.partnerLanguage,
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

  /// 이번 실행에서 보낸 엽서. 최신순이다.
  final sent = <Postcard>[];
  final _previewTime = DateTime.now();
  // 번역이 필요한 받은 엽서는 처음에 번역 중으로 오고, 상세를 세 번 다시 받으면
  // (약 10초 뒤, 실제 AI 처리 시간쯤) 번역이 온다.
  final _detailChecks = <String, int>{};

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
    return PostcardPage(
      items: [
        if (folder == PostcardFolder.sent) ...sent,
        ...ids.map(_postcard),
      ],
    );
  }

  @override
  Future<Postcard> detail(String id) async {
    _detailChecks.update(id, (count) => count + 1, ifAbsent: () => 1);
    return _postcard(id);
  }

  @override
  Future<Postcard> markRead(String id) async {
    _readIds.add(id);
    return _postcard(id);
  }

  static String partnerOf(String matchId) =>
      matchId == 'preview-match-1' ? 'Dusk Wren' : '夕焼けの旅人';

  Postcard _postcard(String id) {
    final sent = id == 'sent-1';
    final older = id == 'received-2';
    // 매칭 0번(불꽃): 내가 먼저 보내고(sent-1) 일본어 사용자가 답장했다(received-1).
    // 매칭 1번(노을): 영어 사용자가 먼저 보냈다(received-2).
    // 받은 엽서에는 화면 언어로 된 번역을 서버처럼 붙인다. 내 엽서는 화면 언어로 쓴 것으로 둔다.
    final language = DalmL10n.current.localeName;
    final source = sent ? language : (older ? 'en' : 'ja');
    final texts = switch (id) {
      'sent-1' => {
        'ko':
            '사진 속 성 위로 쏟아지는 불꽃을 보고 깜짝 놀랐어요. 그날 밤 저도 동네 지붕 위로 터지는 불꽃을 보고 있었거든요.',
        'en': 'I was amazed by the fireworks over the castle in your photo. That night, I was watching fireworks over a rooftop in my neighborhood too.',
        'ja': '写真のお城に降る花火に驚きました。その夜、わたしも近所の屋根の上に上がる花火を見ていたんです。',
      },
      'received-2' => {
        'en': 'Your pink sunset from the hill reminded me of an evening when the sky behind the castle turned the same color. Thank you for sharing it.',
        'ko': '언덕에서 본 분홍빛 노을을 보니, 성 뒤 하늘이 같은 색으로 물들던 저녁이 떠올랐어요. 나눠 줘서 고마워요.',
        'ja': '丘から見た桃色の夕焼けを見て、お城の向こうの空が同じ色に染まった夕方を思い出しました。共有してくれてありがとう。',
      },
      _ => {
        'ja': 'お城の花火を気に入ってもらえてうれしいです。同じ夜に、遠く離れた場所で同じように花火を見上げていたなんて、不思議ですね。',
        'ko': '성 위의 불꽃을 좋아해 줘서 기뻐요. 같은 밤, 멀리 떨어진 곳에서 똑같이 불꽃을 올려다보고 있었다니 신기하네요.',
        'en': "I'm glad you liked the fireworks over the castle. It's amazing that we were both looking up at fireworks on the same night, so far apart.",
      },
    };
    final needed = source != language;
    final pending = needed && (_detailChecks[id] ?? 0) < 3;
    final match = _previewMatches[older ? 1 : 0];
    // 닉네임은 가입한 언어로 정해져 번역되지 않는다. 상대 닉네임도 그 사람 언어로 둔다.
    final matchId = older ? 'preview-match-1' : 'preview-match-0';
    final partner = partnerOf(matchId);
    return Postcard(
      id: id,
      matchId: matchId,
      sender: sent ? _myNickname() : partner,
      receiver: sent ? partner : _myNickname(),
      content: texts[source]!,
      isRead: _readIds.contains(id),
      sentAt: _previewTime.subtract(switch (id) {
        'sent-1' => const Duration(days: 1),
        'received-2' => const Duration(days: 2),
        _ => const Duration(hours: 1),
      }),
      thumbnailUrl: (sent ? match.my : match.partner).url,
      sourceLanguage: source,
      translatedContent: needed && !pending ? texts[language] : null,
      translationStatus: !needed
          ? PostcardTranslationStatus.notNeeded
          : pending
          ? PostcardTranslationStatus.pending
          : PostcardTranslationStatus.completed,
    );
  }
}

final class _FakePostcardComposer implements compose.PostcardRepository {
  const _FakePostcardComposer(this.archive, this.matches);

  final _FakePostcardRepository archive;
  final _FakeMatchRepository matches;

  @override
  Future<sent.Postcard> sendPostcard({
    required String matchId,
    required String content,
    required String idempotencyKey,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final match = await matches.getMatchDetail(matchId);
    matches.sentTo.add(matchId);
    final partner = _FakePostcardRepository.partnerOf(matchId);
    final now = DateTime.now();
    archive.sent.insert(
      0,
      Postcard(
        id: 'sent-now-${now.microsecondsSinceEpoch}',
        matchId: matchId,
        sender: _myNickname(),
        receiver: partner,
        content: content,
        isRead: false,
        sentAt: now,
        thumbnailUrl: match.myPhoto.imageUrl,
      ),
    );
    return sent.Postcard(
      id: archive.sent.first.id,
      matchId: matchId,
      sender: sent.PostcardUser(
        id: 'preview-user',
        nickname: _myNickname(),
        profileImageUrl: null,
      ),
      receiver: sent.PostcardUser(
        id: 'preview-partner',
        nickname: partner,
        profileImageUrl: null,
      ),
      content: content,
      isRead: false,
      readAt: null,
      sentAt: now,
      momentThumbnailUrl: match.myPhoto.imageUrl,
    );
  }
}

/// 서버를 직접 부르는 화면(매칭 평가와 숨기기, 숨긴 엽서, 차단 목록, 신고 내역)에
/// 샘플을 돌려준다.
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

    // 매칭 평가와 숨기기: 저장하지 않고 받은 내용만 돌려준다.
    if (path.startsWith('matches/') && options.method != 'GET') {
      final body = options.data;
      return {
        'match_id': Uri.decodeComponent(path.split('/')[1]),
        if (body is Map) ...Map<String, dynamic>.from(body),
      };
    }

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
              'receiver': {'nickname': _myNickname()},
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
              'moment_thumbnail_url': _Photo.castleSunset.url,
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
      _Photo? my,
      _Photo? partner,
    }) => AppNotification(
      id: id,
      type: type,
      title: title,
      message: message,
      targetType: null,
      targetId: targetId,
      isRead: isRead || _readIds.contains(id),
      createdAt: _createdAt.subtract(ago),
      myImageUrl: my?.url,
      partnerImageUrl: partner?.url,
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
        my: _Photo.fireworksRooftop,
        partner: _Photo.castleFireworks,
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
        my: _Photo.hilltopSunset,
        partner: _Photo.castleSunset,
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
        my: _Photo.stoneWallGarden,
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
        my: _Photo.palmResort,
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
