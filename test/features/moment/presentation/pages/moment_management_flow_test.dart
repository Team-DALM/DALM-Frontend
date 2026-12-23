import 'dart:async';

import 'package:dalm/core/widgets/dalm_dialog.dart';
import 'package:dalm/features/moment/data/providers/moment_data_providers.dart';
import 'package:dalm/features/moment/domain/entities/moment_management.dart';
import 'package:dalm/features/moment/domain/entities/moment_page.dart';
import 'package:dalm/features/moment/domain/entities/moment_status.dart';
import 'package:dalm/features/moment/domain/entities/moment_summary.dart';
import 'package:dalm/features/moment/domain/repositories/moment_management_repository.dart';
import 'package:dalm/features/moment/domain/repositories/moment_repository.dart';
import 'package:dalm/features/moment/presentation/routes/moment_routes.dart';
import 'package:dalm/features/moment/presentation/view_models/moment_management_view_model.dart';
import 'package:dalm/features/moment/presentation/widgets/moment_delete_dialog.dart';
import 'package:flutter/cupertino.dart' show CupertinoSwitch;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  test('알림 설정은 순서대로 저장하고 실패해도 다음 설정을 저장한다', () async {
    final repository = _ManagementRepository();
    final firstRequest = Completer<void>();
    repository.pendingNotification = firstRequest.future;
    final container = ProviderContainer.test(
      overrides: [
        momentManagementRepositoryProvider.overrideWithValue(repository),
      ],
    );
    container.listen(searchNotificationSettingsProvider, (_, _) {});
    await container.read(searchNotificationSettingsProvider.future);
    final controller = container.read(
      searchNotificationSettingsProvider.notifier,
    );

    final firstSave = controller.setSetting(NotificationSetting.match, false);
    final firstFailure = expectLater(firstSave, throwsStateError);
    final secondSave = controller.setSetting(
      NotificationSetting.postcard,
      false,
    );
    await Future<void>.delayed(Duration.zero);
    expect(repository.settingWrites, [NotificationSetting.match]);
    firstRequest.completeError(StateError('첫 번째 저장 실패'));

    await firstFailure;
    await secondSave;
    expect(repository.settingWrites, [
      NotificationSetting.match,
      NotificationSetting.postcard,
    ]);
    final settings = container
        .read(searchNotificationSettingsProvider)
        .requireValue;
    expect(settings.matchEnabled, isTrue);
    expect(settings.postcardEnabled, isFalse);
  });

  testWidgets('결과 알림 변경은 저장되고 시트를 다시 열어도 유지된다', (tester) async {
    final repository = _ManagementRepository();
    await _pump(tester, repository);
    await _openSheet(tester);
    expect(
      tester.widget<CupertinoSwitch>(find.byType(CupertinoSwitch)).value,
      isTrue,
    );
    await tester.tap(find.byType(CupertinoSwitch));
    await tester.pumpAndSettle();
    expect(repository.notificationWrites, [false]);
    expect(
      tester.widget<CupertinoSwitch>(find.byType(CupertinoSwitch)).value,
      isFalse,
    );
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    await _openSheet(tester);
    expect(
      tester.widget<CupertinoSwitch>(find.byType(CupertinoSwitch)).value,
      isFalse,
    );
    expect(repository.deletedIds, isEmpty);
  });

  testWidgets('알림 변경 실패 시 이전 설정과 오류를 보여준다', (tester) async {
    final repository = _ManagementRepository()..notificationError = true;
    await _pump(tester, repository);
    await _openSheet(tester);
    await tester.tap(find.byType(CupertinoSwitch));
    await tester.pumpAndSettle();
    expect(
      tester.widget<CupertinoSwitch>(find.byType(CupertinoSwitch)).value,
      isTrue,
    );
    expect(find.text('알림 설정을 저장하지 못했어요. 다시 시도해주세요.'), findsOneWidget);
  });

  testWidgets('삭제 확인을 취소하면 사진과 탐색 상태를 유지한다', (tester) async {
    final repository = _ManagementRepository();
    await _pump(tester, repository);
    await _openDelete(tester);
    await tester.tap(find.text('계속 탐색하기'));
    await tester.pumpAndSettle();
    expect(repository.deletedIds, isEmpty);
    expect(find.textContaining('탐색 중 4일째'), findsOneWidget);
    expect(find.byType(MomentDeleteDialog), findsNothing);
  });

  testWidgets('확인 후 삭제하고 완료 화면에서 갱신된 목록으로 돌아간다', (tester) async {
    final repository = _ManagementRepository();
    await _pump(tester, repository);
    await _openDelete(tester);
    await tester.tap(find.text('탐색 중단하고 삭제'));
    await tester.pumpAndSettle();
    expect(repository.deletedIds, ['photo-1']);
    expect(find.text('이 장면을 놓아주었어요.'), findsOneWidget);
    expect(find.text('오늘 등록 불가'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('순간들로 돌아가기'), 150);
    await tester.tap(find.text('순간들로 돌아가기'));
    await tester.pumpAndSettle();
    expect(find.text('탐색 중인 순간이 없어요.'), findsOneWidget);
    expect(find.textContaining('탐색 중 4일째'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('등록 가능이면 완료 화면에서 오늘 등록 가능으로 표시한다', (tester) async {
    final repository = _ManagementRepository()..quotaAvailable = true;
    await _pump(tester, repository);
    await _openDelete(tester);
    await tester.tap(find.text('탐색 중단하고 삭제'));
    await tester.pumpAndSettle();
    expect(find.text('오늘 등록 가능'), findsOneWidget);
    expect(find.text('오늘 등록 불가'), findsNothing);
  });

  testWidgets('삭제 오류는 확인 창에서 재시도하며 성공 전에는 완료를 표시하지 않는다', (tester) async {
    final repository = _ManagementRepository()..deleteError = true;
    await _pump(tester, repository);
    await _openDelete(tester);
    await tester.tap(find.text('탐색 중단하고 삭제'));
    await tester.pumpAndSettle();
    expect(find.text('삭제하지 못했어요. 다시 시도해주세요.'), findsOneWidget);
    expect(find.text('이 장면을 놓아주었어요.'), findsNothing);
    repository.deleteError = false;
    await tester.tap(find.text('탐색 중단하고 삭제'));
    await tester.pumpAndSettle();
    expect(find.text('이 장면을 놓아주었어요.'), findsOneWidget);
    expect(repository.deleteCalls, 2);
  });

  testWidgets('삭제 중 중복 클릭과 뒤로가기를 막는다', (tester) async {
    final pending = Completer<void>();
    final repository = _ManagementRepository()..pendingDelete = pending;
    await _pump(tester, repository);
    await _openDelete(tester);
    await tester.tap(find.text('탐색 중단하고 삭제'));
    await tester.pump();
    final button = find.descendant(
      of: find.byType(MomentDeleteDialog),
      matching: find.byWidgetPredicate(
        (widget) => widget is DalmDialogButton && widget.isLoading,
      ),
    );
    expect(button, findsOneWidget);
    await tester.tap(button);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(repository.deleteCalls, 1);
    expect(find.byType(MomentDeleteDialog), findsOneWidget);
    pending.complete();
    await tester.pumpAndSettle();
    expect(find.text('이 장면을 놓아주었어요.'), findsOneWidget);
    expect(repository.deleteCalls, 1);
  });

  testWidgets('등록 가능 여부 조회 실패를 삭제 실패로 취급하지 않는다', (tester) async {
    final repository = _ManagementRepository()..quotaError = true;
    await _pump(tester, repository);
    await _openDelete(tester);
    await tester.tap(find.text('탐색 중단하고 삭제'));
    await tester.pumpAndSettle();
    expect(find.text('이 장면을 놓아주었어요.'), findsOneWidget);
    expect(find.text('오늘 화면에서 확인'), findsOneWidget);
    expect(repository.deleteCalls, 1);
  });
}

Future<void> _pump(
  WidgetTester tester,
  _ManagementRepository repository,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(375, 812);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  final router = GoRouter(
    initialLocation: '/moments/photo-1',
    routes: [...momentShellRoutes, ...momentRootRoutes],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        momentRepositoryProvider.overrideWithValue(
          _MomentsRepository(repository),
        ),
        momentManagementRepositoryProvider.overrideWithValue(repository),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _openSheet(WidgetTester tester) async {
  await tester.tap(find.byTooltip('더보기'));
  await tester.pumpAndSettle();
}

Future<void> _openDelete(WidgetTester tester) async {
  await _openSheet(tester);
  await tester.tap(find.text('탐색 중단 및 사진 삭제'));
  await tester.pumpAndSettle();
  expect(find.text('이 장면의 탐색을\n중단할까요?'), findsOneWidget);
}

final class _ManagementRepository implements MomentManagementRepository {
  SearchNotificationSettings settings = const SearchNotificationSettings(
    matchEnabled: true,
    searchExpiredEnabled: true,
  );
  final notificationWrites = <bool>[];
  final settingWrites = <NotificationSetting>[];
  Future<void>? pendingNotification;
  final deletedIds = <String>[];
  int deleteCalls = 0;
  bool deleteError = false;
  bool quotaError = false;
  bool quotaAvailable = false;
  bool notificationError = false;
  Completer<void>? pendingDelete;
  @override
  Future<SearchNotificationSettings> getSearchNotifications() async => settings;
  @override
  Future<SearchNotificationSettings> setSearchNotifications(
    bool enabled,
  ) async {
    if (notificationError) throw Exception('저장 실패');
    notificationWrites.add(enabled);
    return settings = SearchNotificationSettings(
      matchEnabled: enabled,
      searchExpiredEnabled: enabled,
    );
  }

  @override
  Future<SearchNotificationSettings> setNotificationSetting(
    NotificationSetting setting,
    bool enabled,
  ) async {
    settingWrites.add(setting);
    if (setting == NotificationSetting.match) {
      await pendingNotification;
      return settings = settings.copyWith(matchEnabled: enabled);
    }
    return settings = settings.copyWith(postcardEnabled: enabled);
  }

  @override
  Future<void> deletePhoto(String photoId) async {
    deleteCalls++;
    if (deleteError) throw Exception('삭제 실패');
    if (pendingDelete != null) await pendingDelete!.future;
    deletedIds.add(photoId);
  }

  @override
  Future<bool> canRegisterToday() async {
    if (quotaError) throw Exception('조회 실패');
    return quotaAvailable;
  }
}

final class _MomentsRepository implements MomentRepository {
  _MomentsRepository(this.management);
  final _ManagementRepository management;
  @override
  Future<MomentPage> getMoments({
    required MomentStatus status,
    String? month,
    String? cursor,
    int size = 20,
  }) async {
    if (status != MomentStatus.searching ||
        management.deletedIds.contains('photo-1')) {
      return const MomentPage(items: [], hasNext: false);
    }
    return MomentPage(
      items: [
        MomentSummary(
          photoId: 'photo-1',
          imageUrl: 'https://example.com/photo.jpg',
          status: MomentStatus.searching,
          registeredAt: DateTime.now(),
          searchExpiresAt: DateTime.now().add(const Duration(days: 4)),
          remainingDays: 4,
          aiTitle: '비가 그친 골목의 빛',
        ),
      ],
      hasNext: false,
    );
  }
}
