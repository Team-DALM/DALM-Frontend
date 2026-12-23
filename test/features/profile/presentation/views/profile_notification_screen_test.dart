import 'package:dalm/features/moment/data/providers/moment_data_providers.dart';
import 'package:dalm/features/moment/domain/entities/moment_management.dart';
import 'package:dalm/features/moment/domain/repositories/moment_management_repository.dart';
import 'package:dalm/features/notification/data/providers/notification_data_providers.dart';
import 'package:dalm/features/notification/data/services/notification_permission_service.dart';
import 'package:dalm/features/notification/presentation/providers/fcm_registration_providers.dart';
import 'package:dalm/features/profile/presentation/views/profile_notification_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const blocked = '휴대폰에서 DALM 알림이 허용되지 않아, 아래에서 켜 둔 알림도 오지 않아요.';

  testWidgets('휴대폰이 알림을 막고 있으면 안내하고 휴대폰 설정을 연다', (tester) async {
    final permission = _FakePermissionService(
      AppNotificationPermissionStatus.denied,
    );
    final settings = _FakeManagementRepository();
    await _open(tester, permission: permission, settings: settings);

    expect(find.text(blocked), findsOneWidget);
    await tester.tap(find.text('설정 열기'));
    await tester.pumpAndSettle();
    expect(permission.openedSettings, 1);
    expect(permission.requested, 0);

    // 스위치는 서버 설정이라 그대로 바꿀 수 있다.
    await tester.tap(find.text('새 엽서 도착'));
    await tester.pumpAndSettle();
    expect(settings.saved, [(NotificationSetting.postcard, false)]);

    // 휴대폰 설정에서 켜고 돌아오면 안내가 사라진다.
    permission.status = AppNotificationPermissionStatus.authorized;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text(blocked), findsNothing);
    expect(find.text('새 엽서 도착'), findsOneWidget);
  });

  testWidgets('알림을 허용했거나 확인하지 못했으면 안내하지 않는다', (tester) async {
    for (final status in [
      AppNotificationPermissionStatus.authorized,
      AppNotificationPermissionStatus.provisional,
      null,
    ]) {
      await _open(
        tester,
        permission: _FakePermissionService(status),
        settings: _FakeManagementRepository(),
      );
      expect(find.text('새 엽서 도착'), findsOneWidget);
      expect(find.text(blocked), findsNothing);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('아직 물은 적이 없으면 화면에서 바로 묻는다', (tester) async {
    final permission = _FakePermissionService(
      AppNotificationPermissionStatus.notDetermined,
    );
    await _open(
      tester,
      permission: permission,
      settings: _FakeManagementRepository(),
    );

    expect(find.text(blocked), findsOneWidget);
    await tester.tap(find.text('알림 허용하기'));
    await tester.pumpAndSettle();

    expect(permission.requested, 1);
    expect(permission.openedSettings, 0);
    expect(find.text(blocked), findsNothing);
  });

  testWidgets('줄 전체가 이름과 켜짐 여부를 가진 하나의 스위치다', (tester) async {
    final semantics = tester.ensureSemantics();
    final settings = _FakeManagementRepository();
    await _open(
      tester,
      permission: _FakePermissionService(
        AppNotificationPermissionStatus.denied,
      ),
      settings: settings,
    );

    final row = find.semantics.byLabel('새 엽서 도착\n익명 엽서가 도착하면 알려드려요.');
    expect(
      row,
      isSemantics(
        hasToggledState: true,
        isToggled: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    // 네 줄과 안내의 버튼 모두 44보다 높고 이름이 있다.
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    tester.semantics.tap(row);
    await tester.pumpAndSettle();
    expect(settings.saved, [(NotificationSetting.postcard, false)]);
    expect(row, isSemantics(hasToggledState: true, isToggled: false));
    semantics.dispose();
  });
}

Future<void> _open(
  WidgetTester tester, {
  required _FakePermissionService permission,
  required _FakeManagementRepository settings,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        notificationPermissionServiceProvider.overrideWithValue(permission),
        momentManagementRepositoryProvider.overrideWithValue(settings),
        startFcmRegistrationProvider.overrideWithValue(
          () => permission.requestPermission(),
        ),
      ],
      child: const MaterialApp(home: ProfileNotificationScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

final class _FakePermissionService implements NotificationPermissionService {
  _FakePermissionService(this.status);

  /// null이면 확인하지 못한다.
  AppNotificationPermissionStatus? status;
  int requested = 0;
  int openedSettings = 0;

  @override
  Future<AppNotificationPermissionStatus> getPermissionStatus() async =>
      status ?? (throw StateError('확인 실패'));

  @override
  Future<AppNotificationPermissionStatus> requestPermission() async {
    requested++;
    return status = AppNotificationPermissionStatus.authorized;
  }

  @override
  Future<bool> openSettings() async {
    openedSettings++;
    return true;
  }
}

final class _FakeManagementRepository implements MomentManagementRepository {
  final saved = <(NotificationSetting, bool)>[];
  var _settings = const SearchNotificationSettings();

  @override
  Future<SearchNotificationSettings> getSearchNotifications() async =>
      _settings;

  @override
  Future<SearchNotificationSettings> setNotificationSetting(
    NotificationSetting setting,
    bool enabled,
  ) async {
    saved.add((setting, enabled));
    return _settings = _settings.copyWith(
      postcardEnabled: setting == NotificationSetting.postcard ? enabled : null,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
