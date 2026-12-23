import 'dart:async';

import 'package:dalm/app/router/app_router.dart';
import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/features/match/data/providers/match_data_providers.dart';
import 'package:dalm/features/match/domain/entities/match_detail.dart';
import 'package:dalm/features/match/domain/repositories/match_repository.dart';
import 'package:dalm/features/match/presentation/pages/match_detail_page.dart';
import 'package:dalm/features/postcard/domain/postcard_repository.dart';
import 'package:dalm/features/postcard/presentation/postcard_providers.dart';
import 'package:dalm/features/notification/data/providers/notification_data_providers.dart';
import 'package:dalm/features/notification/domain/entities/app_notification.dart';
import 'package:dalm/features/notification/domain/entities/notification_page.dart';
import 'package:dalm/features/notification/domain/repositories/notification_repository.dart';
import 'package:dalm/features/notification/presentation/views/notification_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final unreadMarker = find.byWidgetPredicate(
    (widget) => widget is Semantics && widget.properties.label == '읽지 않음',
  );
  testWidgets('줄마다 날짜를 적고 안 읽은 알림에만 상태 점을 표시한다', (tester) async {
    await _openScreen(tester, _FakeNotificationRepository());

    expect(find.text('방금 전'), findsOneWidget);
    expect(find.text('어제 23:59'), findsOneWidget);
    expect(find.text('오늘'), findsNothing);
    expect(find.text('1'), findsOneWidget);
    expect(unreadMarker, findsOneWidget);

    await tester.tap(find.text('안 읽음'));
    await tester.pumpAndSettle();
    expect(find.text('방금 전'), findsOneWidget);
    expect(find.text('어제 23:59'), findsNothing);
    expect(find.text('탐색을 시작했어요'), findsNothing);

    await tester.tap(find.text('모두 읽음'));
    await tester.pumpAndSettle();
    expect(find.text('새 알림을 모두 확인했어요.'), findsOneWidget);
    await tester.tap(find.text('전체 알림 보기'));
    await tester.pumpAndSettle();
    expect(find.text('어제 23:59'), findsOneWidget);
    expect(unreadMarker, findsNothing);
  });

  testWidgets('사진이 있는 알림만 오른쪽에 사진을 붙인다', (tester) async {
    await _openScreen(tester, _FakeNotificationRepository());

    Finder photosIn(String title) => find.descendant(
      of: find.ancestor(of: find.text(title), matching: find.byType(InkWell)),
      matching: find.byType(Image),
    );
    // 엽서 알림은 두 장을 겹치고, 탐색 알림은 한 장, 사진이 없으면 글만.
    expect(photosIn('새 엽서가 도착했어요'), findsNWidgets(2));
    expect(photosIn('탐색을 시작했어요'), findsOneWidget);

    final repository = _FakeNotificationRepository(withImages: false);
    await _openScreen(tester, repository);
    expect(photosIn('새 엽서가 도착했어요'), findsNothing);
  });

  testWidgets('삭제에 실패하면 표시를 유지하고 성공하면 새로고침 후에도 빠진다', (tester) async {
    final repository = _FakeNotificationRepository()..failDelete = true;
    await _openScreen(tester, repository);

    final envelope = find.byKey(const ValueKey('dismiss-postcard'));
    await tester.drag(envelope, const Offset(-700, 0));
    await tester.pumpAndSettle();
    expect(find.text('알림을 삭제하지 못했어요. 다시 시도해주세요.'), findsOneWidget);
    expect(find.text('새 엽서가 도착했어요'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    repository.failDelete = false;
    await tester.drag(envelope, const Offset(-700, 0));
    await tester.pumpAndSettle();
    expect(repository.deletedIds, ['postcard']);
    expect(find.text('새 엽서가 도착했어요'), findsNothing);
    expect(find.text('방금 전'), findsNothing);
    expect(find.text('1'), findsNothing);
    expect(find.text('어제 23:59'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, 350));
    await tester.pumpAndSettle();
    expect(repository.requestCount, greaterThan(1));
    expect(find.text('새 엽서가 도착했어요'), findsNothing);
  });

  testWidgets('새로고침이나 탭 바꾸기에 실패하면 보던 목록을 두고 알려 준다', (tester) async {
    final repository = _FakeNotificationRepository();
    await _openScreen(tester, repository);
    repository.failList = true;

    await tester.drag(find.byType(ListView), const Offset(0, 350));
    await tester.pumpAndSettle();
    expect(find.text('새 엽서가 도착했어요'), findsOneWidget);
    expect(find.text('알림을 불러오지 못했어요.'), findsOneWidget);
    expect(find.text('다시 시도'), findsNothing);
    await tester.pumpAndSettle(const Duration(seconds: 5));
    expect(find.text('알림을 불러오지 못했어요.'), findsNothing);

    await tester.tap(find.text('안 읽음'));
    await tester.pumpAndSettle();
    expect(find.text('새 엽서가 도착했어요'), findsOneWidget);
    // 전체 탭에 그대로 있어 읽은 알림도 보인다.
    expect(find.text('탐색을 시작했어요'), findsOneWidget);
    expect(find.text('알림을 불러오지 못했어요.'), findsOneWidget);

    repository.failList = false;
    await tester.tap(find.text('안 읽음'));
    await tester.pumpAndSettle();
    expect(find.text('탐색을 시작했어요'), findsNothing);
  });

  testWidgets('탐색 시작 알림은 읽음 처리하고 사진과 함께 목록에 머문다', (tester) async {
    final repository = _FakeNotificationRepository(searchRead: false);
    await _openApp(tester, repository);

    final notification = find.text('탐색을 시작했어요');
    await tester.tap(notification);
    await tester.pumpAndSettle();

    expect(repository.markedIds, ['search']);
    expect(find.text('알림'), findsOneWidget);
    expect(notification, findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    // 서버의 읽음 응답에는 사진 주소가 없어도 목록의 사진은 남는다.
    expect(
      find.descendant(
        of: find.ancestor(of: notification, matching: find.byType(InkWell)),
        matching: find.byType(Image),
      ),
      findsOneWidget,
    );
  });

  testWidgets('읽음 응답을 기다리지 않고 받은 엽서를 연다', (tester) async {
    final pendingRead = Completer<void>();
    final repository = _FakeNotificationRepository()
      ..readResponse = pendingRead.future;
    await _openApp(tester, repository);

    await tester.tap(find.text('새 엽서가 도착했어요'));
    await tester.pumpAndSettle();

    expect(repository.markedIds, ['postcard']);
    expect(pendingRead.isCompleted, isFalse);
    expect(
      tester.widget<SelectableText>(find.byType(SelectableText)).data,
      '받은 엽서 본문',
    );

    pendingRead.complete();
    await tester.tap(find.byTooltip('뒤로 가기'));
    await tester.pumpAndSettle();
    expect(find.text('알림'), findsOneWidget);
  });

  testWidgets('읽음 처리가 실패해도 매칭 상세로 이동하고 알림으로 돌아온다', (tester) async {
    final pendingRead = Completer<void>();
    final matches = _FakeMatchRepository();
    final repository = _FakeNotificationRepository()
      ..readResponse = pendingRead.future;
    await _openApp(tester, repository, matches: matches);

    await tester.tap(find.text('닮은 순간을 발견했어요'));
    await tester.pumpAndSettle();
    pendingRead.completeError(StateError('읽음 요청을 처리하지 못함'));
    await tester.pumpAndSettle();

    expect(matches.opened, ['match-id']);
    expect(find.byType(MatchDetailPage), findsOneWidget);

    await tester.tap(find.byTooltip('뒤로 가기'));
    await tester.pumpAndSettle();
    expect(find.text('닮은 순간을 발견했어요'), findsOneWidget);
    expect(find.text('알림을 읽음 처리하지 못했어요.'), findsOneWidget);
  });
}

Future<void> _openScreen(
  WidgetTester tester,
  _FakeNotificationRepository repository,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [notificationRepositoryProvider.overrideWithValue(repository)],
      child: const MaterialApp(home: NotificationScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _openApp(
  WidgetTester tester,
  _FakeNotificationRepository repository, {
  _FakeMatchRepository? matches,
}) async {
  if (matches != null) {
    repository._items.insert(
      1,
      AppNotification(
        id: 'matched',
        type: 'MATCHED',
        title: '닮은 순간을 발견했어요',
        message: '매칭을 확인해보세요.',
        targetType: 'MATCH',
        targetId: 'match-id',
        isRead: false,
        createdAt: repository._items.first.createdAt,
      ),
    );
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appInitialLocationProvider.overrideWithValue(AppRoutes.notifications),
        notificationRepositoryProvider.overrideWithValue(repository),
        matchRepositoryProvider.overrideWithValue(
          matches ?? _FakeMatchRepository(),
        ),
        postcardRepositoryProvider.overrideWithValue(_FakePostcardRepository()),
      ],
      child: const _TestApp(),
    ),
  );
  await tester.pumpAndSettle();
}

class _TestApp extends ConsumerWidget {
  const _TestApp();

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      MaterialApp.router(routerConfig: ref.watch(appRouterProvider));
}

final class _FakeMatchRepository implements MatchRepository {
  final opened = <String>[];

  @override
  Future<MatchDetail> getMatchDetail(String matchId) async {
    opened.add(matchId);
    return MatchDetail.preview(
      id: matchId,
      myPhotoId: 'photo',
      myImageUrl: 'https://example.com/my.jpg',
      partnerImageUrl: 'https://example.com/their.jpg',
      matchedAt: DateTime(2026, 12, 5),
      explanation: '',
      postcardPermission: PostcardPermission.waitingForReply,
    );
  }
}

final class _FakePostcardRepository implements PostcardRepository {
  @override
  Future<PostcardPage> list(
    PostcardFolder folder, {
    String? cursor,
    String? matchId,
  }) async => PostcardPage(
    items: [if (folder == PostcardFolder.received) await detail('postcard-id')],
  );

  @override
  Future<Postcard> detail(String id) async => Postcard(
    id: id,
    matchId: 'match-id',
    sender: '산책',
    receiver: '나',
    content: '받은 엽서 본문',
    isRead: true,
    sentAt: DateTime(2026, 12, 5),
    thumbnailUrl: 'https://example.com/my.jpg',
  );

  @override
  Future<Postcard> markRead(String id) => detail(id);
}

final class _FakeNotificationRepository implements NotificationRepository {
  _FakeNotificationRepository({
    bool searchRead = true,
    bool withImages = true,
  }) {
    final now = DateTime.now();
    _items = [
      AppNotification(
        id: 'postcard',
        type: 'POSTCARD_RECEIVED',
        title: '새 엽서가 도착했어요',
        message: '당신의 순간에 따뜻한 답장이 도착했어요.',
        targetType: 'POSTCARD',
        targetId: 'postcard-id',
        isRead: false,
        createdAt: now,
        myImageUrl: withImages ? 'https://example.com/my.jpg' : null,
        partnerImageUrl: withImages ? 'https://example.com/their.jpg' : null,
      ),
      AppNotification(
        id: 'search',
        type: 'VALIDATION_PASSED',
        title: '탐색을 시작했어요',
        message: '닮은 장면을 찾고 있어요.',
        targetType: 'PHOTO',
        targetId: 'photo-id',
        isRead: searchRead,
        createdAt: DateTime(now.year, now.month, now.day - 1, 23, 59),
        myImageUrl: withImages ? 'https://example.com/search.jpg' : null,
      ),
    ];
  }

  late List<AppNotification> _items;
  final deletedIds = <String>[];
  final markedIds = <String>[];
  Future<void>? readResponse;
  bool failDelete = false;
  bool failList = false;
  int requestCount = 0;

  @override
  Future<NotificationPage> getNotifications({
    bool unreadOnly = false,
    int size = 20,
    String? cursor,
  }) async {
    requestCount++;
    if (failList) throw StateError('연결 끊김');
    final unread = _items.where((item) => !item.isRead).toList();
    return NotificationPage(
      items: unreadOnly ? unread : List.of(_items),
      unreadCount: unread.length,
      nextCursor: null,
      hasNext: false,
    );
  }

  @override
  Future<AppNotification> markAsRead(String notificationId) async {
    markedIds.add(notificationId);
    await readResponse;
    final index = _items.indexWhere((item) => item.id == notificationId);
    final read = _items[index] = _items[index].copyWith(isRead: true);
    // 서버의 읽음 응답(NotificationData)처럼 사진 주소는 빼고 돌려준다.
    return AppNotification(
      id: read.id,
      type: read.type,
      title: read.title,
      message: read.message,
      targetType: read.targetType,
      targetId: read.targetId,
      isRead: read.isRead,
      createdAt: read.createdAt,
    );
  }

  @override
  Future<void> markAllAsRead() async {
    _items = _items.map((item) => item.copyWith(isRead: true)).toList();
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    if (failDelete) throw StateError('삭제 실패');
    deletedIds.add(notificationId);
    _items.removeWhere((item) => item.id == notificationId);
  }
}
