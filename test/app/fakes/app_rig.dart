import 'dart:async';
import 'dart:io';

import 'package:dalm/app/app.dart';
import 'package:dalm/app/router/app_router.dart';
import 'package:dalm/core/network/dio_provider.dart';
import 'package:dalm/core/storage/token_storage_provider.dart';
import 'package:dalm/features/home/data/providers/home_data_providers.dart';
import 'package:dalm/features/home/domain/entities/home_overview.dart';
import 'package:dalm/features/home/domain/entities/home_searching_moment.dart';
import 'package:dalm/features/home/domain/repositories/home_repository.dart';
import 'package:dalm/features/match/data/providers/match_data_providers.dart';
import 'package:dalm/features/match/domain/entities/match_detail.dart';
import 'package:dalm/features/match/domain/repositories/match_repository.dart';
import 'package:dalm/features/notification/presentation/providers/unread_notification_count_provider.dart';
import 'package:dalm/features/photo/data/providers/photo_analysis_providers.dart';
import 'package:dalm/features/photo/data/providers/photo_upload_providers.dart';
import 'package:dalm/features/photo/domain/entities/photo_analysis_progress.dart';
import 'package:dalm/features/photo/domain/repositories/photo_analysis_repository.dart';
import 'package:dalm/features/postcard/domain/postcard_repository.dart';
import 'package:dalm/features/postcard/presentation/postcard_providers.dart';
import 'package:dalm/features/safety/data/providers/safety_data_providers.dart';
import 'package:dalm/features/safety/domain/entities/report.dart';
import 'package:dalm/features/safety/domain/repositories/safety_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/fakes/auth_fakes.dart';
import '../../features/photo/fakes/scripted_photo_upload_repository.dart';

/// 실제 앱과 라우터를 띄우고 서버만 가짜로 바꾼 것. 화면 사이의 움직임을 볼 때 쓴다.
class AppRig {
  AppRig({RigPostcardRepository? postcards})
    : postcards = postcards ?? RigPostcardRepository();

  late final ProviderContainer container;
  final upload = ScriptedPhotoUploadRepository();
  final progress = StreamController<PhotoAnalysisProgress>.broadcast();
  final home = RigHomeRepository();
  final safety = RigSafetyRepository();
  final RigPostcardRepository postcards;
  final matches = RigMatchRepository();

  /// 넣어 두면 그 요청은 끝낼 때까지 응답하지 않는다.
  Completer<void>? viewedGate;
  Completer<void>? hideGate;

  GoRouter get router => container.read(appRouterProvider);

  /// 아래부터 쌓인 화면들. 탭 화면은 shell(탭 위치)로 적는다.
  List<String> get stack => [
    for (final match in router.routerDelegate.currentConfiguration.matches)
      match is ShellRouteMatch
          ? 'shell(${match.matches.map((e) => e.matchedLocation).join(',')})'
          : match.matchedLocation,
  ];
}

Future<AppRig> pumpAppRig(
  WidgetTester tester,
  String location, {
  List<Override> overrides = const [],
  RigPostcardRepository? postcards,
}) async {
  SharedPreferences.setMockInitialValues({});
  dotenv.loadFromString(envString: 'API_BASE_URL=https://example.com/v1/');
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);

  final rig = AppRig(postcards: postcards);
  addTearDown(rig.progress.close);
  rig.container = ProviderContainer.test(
    retry: (_, _) => null,
    overrides: [
      appInitialLocationProvider.overrideWithValue(location),
      tokenStorageProvider.overrideWithValue(
        MemoryTokenStorage(accessToken: 'access', refreshToken: 'refresh'),
      ),
      homeRepositoryProvider.overrideWithValue(rig.home),
      matchRepositoryProvider.overrideWithValue(rig.matches),
      postcardRepositoryProvider.overrideWithValue(rig.postcards),
      safetyRepositoryProvider.overrideWithValue(rig.safety),
      unreadNotificationCountProvider.overrideWithBuild((_, _) async => 0),
      photoUploadRepositoryProvider.overrideWithValue(rig.upload),
      photoAnalysisRepositoryProvider.overrideWithValue(
        _RigAnalysisRepository(rig.progress.stream),
      ),
      markMatchViewedProvider.overrideWithValue(
        (_) async => rig.viewedGate?.future,
      ),
      updateMatchVisibilityProvider.overrideWithValue(
        (_, _) async => rig.hideGate?.future,
      ),
      ...overrides,
    ],
  );
  rig.container.read(dioProvider).httpClientAdapter = _NoNetwork();
  await tester.pumpWidget(
    UncontrolledProviderScope(container: rig.container, child: const DalmApp()),
  );
  await settle(tester);
  return rig;
}

/// 끝나지 않는 움직임이 있어도 멈추지 않게 정해진 시간만 흘려보낸다.
Future<void> settle(WidgetTester tester, [int milliseconds = 1500]) async {
  for (var i = 0; i < milliseconds; i += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

class _NoNetwork implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(options, stream, cancelFuture) async =>
      throw const SocketException('offline');

  @override
  void close({bool force = false}) {}
}

class RigHomeRepository implements HomeRepository {
  bool offline = false;

  @override
  Future<HomeOverview> getHomeOverview() async => HomeOverview(
    canRegister: !offline,
    todayPhoto: null,
    searchingMoments: [
      if (!offline)
        HomeSearchingMoment(
          id: 'searching-1',
          imageUrl: 'https://example.com/a.jpg',
          aiTitle: '아침 바다',
          registeredAt: DateTime.utc(2026, 12, 20),
          searchExpiresAt: DateTime.utc(2026, 12, 27),
          remainingDays: 4,
        ),
    ],
    recentMatch: null,
    unviewedMatchCount: 0,
    failedSections: offline ? HomeSection.values.toSet() : const {},
  );
}

class RigMatchRepository implements MatchRepository {
  PostcardPermission permission = PostcardPermission.canSend;

  /// 넣어 두면 다음 요청 한 번이 이 오류로 끝난다.
  Object? failOnce;

  @override
  Future<MatchDetail> getMatchDetail(String matchId) async {
    if (failOnce case final error?) {
      failOnce = null;
      throw error;
    }
    final at = DateTime.utc(2026, 12, 20);
    MatchPhoto photo(String id) => MatchPhoto(
      id: id,
      imageUrl: 'https://example.com/$id.jpg',
      registeredAt: at,
      deleted: false,
    );
    return MatchDetail(
      matchId: matchId,
      myPhoto: photo('photo-1'),
      partnerPhoto: photo('photo-2'),
      partner: const MatchPartner(
        id: 'partner-1',
        nickname: '산책',
        profileImageUrl: null,
      ),
      explanation: '창 너머 풍경이 닮았어요.',
      matchedAt: at,
      postcardPermission: permission,
    );
  }
}

class RigSafetyRepository implements SafetyRepository {
  Completer<void>? blockGate;

  @override
  Future<void> blockUser(String userId) async => blockGate?.future;

  @override
  Future<Report> report({
    required ReportTargetType targetType,
    required String targetId,
    required String reasonCode,
    String? detail,
  }) async => throw UnimplementedError();
}

Postcard rigPostcard(
  String id,
  String content,
  DateTime sentAt, {
  bool mine = false,
}) => Postcard(
  id: id,
  matchId: 'match-1',
  sender: mine ? '나' : '산책',
  receiver: mine ? '산책' : '나',
  content: content,
  isRead: true,
  sentAt: sentAt,
  thumbnailUrl: 'https://example.com/a.jpg',
);

class RigPostcardRepository implements PostcardRepository {
  final received = [
    rigPostcard('received-1', '안녕하세요', DateTime.utc(2026, 12, 1)),
  ];
  final sent = <Postcard>[];

  @override
  Future<PostcardPage> list(
    PostcardFolder folder, {
    String? cursor,
    String? matchId,
  }) async => PostcardPage(
    items: [...folder == PostcardFolder.received ? received : sent],
  );

  @override
  Future<Postcard> detail(String id) async => received.first;

  @override
  Future<Postcard> markRead(String id) async => received.first;
}

class _RigAnalysisRepository implements PhotoAnalysisRepository {
  _RigAnalysisRepository(this.stream);

  final Stream<PhotoAnalysisProgress> stream;

  @override
  Stream<PhotoAnalysisProgress> watchProgress(String photoId) => stream;

  @override
  Future<void> deletePhoto(String photoId) async {}
}
