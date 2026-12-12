import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/router/app_router.dart';
import 'app/router/app_routes.dart';
import 'core/bootstrap/bootstrap.dart';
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
import 'features/moment/domain/entities/moment_management.dart';
import 'features/moment/domain/repositories/moment_management_repository.dart';
import 'features/moment/domain/repositories/moment_repository.dart';
import 'features/notification/presentation/providers/unread_notification_count_provider.dart';
import 'features/postcard/domain/postcard_repository.dart';
import 'features/postcard/presentation/postcard_providers.dart';

// false: 오늘 사진 탐색 화면 / true: 최근 매칭 아래의 compact 탐색 화면
const _showRecentMatch = bool.fromEnvironment('DALM_PREVIEW_RECENT_MATCH');

enum _TodayPreviewState { validating, rejected, searching, matched }

const _todayPreviewState = _TodayPreviewState.rejected;

Future<void> main() async {
  final previewMoments = _FakeMomentRepository();
  final previewHome = _FakeHomeRepository();

  await bootstrap(
    app: ProviderScope(
      overrides: [
        appInitialLocationProvider.overrideWithValue(AppRoutes.moments),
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
      ],
      child: const DalmApp(),
    ),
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
        HomeSearchingMoment(
          id: 'preview-searching-photo-0',
          imageUrl: 'https://picsum.photos/id/1011/800/1000',
          aiTitle: '저녁빛이 드는 창가',
          registeredAt: DateTime.utc(2026, 8, 3),
          searchExpiresAt: DateTime.utc(2026, 8, 10),
          remainingDays: 4,
        ),
        HomeSearchingMoment(
          id: 'preview-searching-photo-1',
          imageUrl: 'https://picsum.photos/id/1039/800/1000',
          aiTitle: '비 오는 골목의 우산',
          registeredAt: DateTime.utc(2026, 8, 5),
          searchExpiresAt: DateTime.utc(2026, 8, 12),
          remainingDays: 6,
        ),
      ],
      recentMatch: _showRecentMatch && !hasViewedRecentMatch
          ? HomeRecentMatch(
              matchId: 'preview-match-0',
              myPhotoId: 'fake-my-photo-1',
              myImageUrl: 'https://picsum.photos/id/1060/800/1000',
              partnerImageUrl: 'https://picsum.photos/id/1040/800/1000',
              aiTitle: '3일 전 남긴 장면이\n오늘 누군가와 이어졌어요.',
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
      rejectionMessage: '사진이 너무 어두워 장면을 확인하기 어려워요.',
    ),
    _TodayPreviewState.searching => HomeTodayPhoto(
      id: 'fake-today-photo-1',
      imageUrl: 'https://picsum.photos/id/1060/800/1000',
      status: HomeTodayPhotoStatus.searching,
      registeredAt: now.subtract(const Duration(hours: 2)),
      aiTitle: '가장 가까운 장면부터 살펴보고 있어요.',
      searchExpiresAt: now.add(const Duration(days: 7)),
      remainingDays: 7,
    ),
    _TodayPreviewState.matched => HomeTodayPhoto(
      id: 'fake-today-photo-1',
      imageUrl: 'https://picsum.photos/id/1060/800/1000',
      status: HomeTodayPhotoStatus.matched,
      registeredAt: now.subtract(const Duration(hours: 2)),
      aiTitle: '오늘 남긴 장면과 닮은\n시선이 벌써 도착했어요.',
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
      const titles = ['비가 그친 골목의 빛', '창가에 머문 오후', '저녁 하늘의 색'];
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
      const titles = ['저녁 하늘을 올려다본 순간', '창가에 오래 머물던 아침', '비가 그친 골목의 붉은 빛'];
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
    if (status != MomentStatus.matched) {
      return const moments.MomentPage(items: [], hasNext: false);
    }
    final now = DateTime.now();
    const titles = [
      '같은 방향을 바라본 두 장면',
      '비가 그친 뒤 같은 빛을 본 순간',
      '서로 다른 창가에 머문 햇빛',
      '닮은 하늘 아래 남긴 하루',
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
      explanation: '저녁 어스름이 감싼 하늘을 두 사람 모두 바라봤어요.',
      matchedAt: DateTime.now().subtract(Duration(days: index)),
      postcardPermission: PostcardPermission.values[index],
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

  @override
  Future<PostcardPage> list(
    PostcardFolder folder, {
    String? cursor,
    String? matchId,
  }) async {
    final ids = switch (folder) {
      PostcardFolder.received => ['received-1', 'received-2'],
      PostcardFolder.sent => ['sent-1'],
    };
    return PostcardPage(items: ids.map(_postcard).toList());
  }

  @override
  Future<Postcard> detail(String id) async => _postcard(id);

  @override
  Future<Postcard> markRead(String id) async {
    _readIds.add(id);
    return _postcard(id);
  }

  Postcard _postcard(String id) {
    final sent = id == 'sent-1';
    final older = id == 'received-2';
    return Postcard(
      id: id,
      matchId: older ? 'preview-match-1' : 'preview-match-0',
      sender: sent ? '나' : '낯선 이',
      receiver: sent ? '낯선 이' : '나',
      content: sent
          ? '서로 다른 곳에서 같은 빛을 보고 있었다는 게 신기했어요.'
          : older
          ? '사진 속 고요한 오후가 오래 기억에 남았어요.'
          : '당신이 남긴 장면 덕분에 비가 갠 골목의 빛을 다시 떠올렸어요.',
      isRead: _readIds.contains(id),
      sentAt: _previewTime.subtract(switch (id) {
        'sent-1' => const Duration(days: 1),
        'received-2' => const Duration(days: 2),
        _ => const Duration(hours: 1),
      }),
      thumbnailUrl: 'https://picsum.photos/id/${sent ? 1060 : 1040}/400/500',
    );
  }
}
