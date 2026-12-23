import 'dart:async';

import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/core/network/auth/session_end.dart';
import 'package:dalm/core/storage/token_storage_provider.dart';
import 'package:dalm/features/auth/data/providers/auth_data_providers.dart';
import 'package:dalm/features/notification/presentation/providers/fcm_registration_providers.dart';
import 'package:dalm/features/profile/data/providers/profile_data_providers.dart';
import 'package:dalm/features/profile/domain/entities/profile_login_provider.dart';
import 'package:dalm/features/profile/domain/entities/profile_overview.dart';
import 'package:dalm/features/profile/domain/repositories/profile_repository.dart';
import 'package:dalm/features/profile/presentation/views/profile_account_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/fakes/auth_fakes.dart';

const _logoutFailed = '로그아웃에 실패했어요. 다시 시도해 주세요.';
const _deleteFailed = '회원 탈퇴에 실패했어요. 다시 시도해 주세요.';

void main() {
  late MemoryTokenStorage tokenStorage;
  late _ProfileRepository profile;
  late FakeKakaoAuthRepository kakao;
  late ProviderContainer container;
  late GoRouter router;
  late List<String> steps;

  setUp(() {
    tokenStorage = MemoryTokenStorage(
      accessToken: 'access',
      refreshToken: 'refresh',
    );
    steps = [];
    profile = _ProfileRepository(() async => steps.add('withdraw'));
    kakao = FakeKakaoAuthRepository();
  });

  Future<void> pumpAccount(
    WidgetTester tester, {
    Future<ProfileLoginProvider> Function()? provider,
    Future<void> Function()? onLogout,
    Future<void> Function()? onStopPush,
  }) async {
    container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        tokenStorageProvider.overrideWithValue(tokenStorage),
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository(tokenStorage, onLogout: onLogout),
        ),
        kakaoAuthRepositoryProvider.overrideWithValue(kakao),
        profileRepositoryProvider.overrideWithValue(profile),
        profileLoginProviderProvider.overrideWith(
          (_) => provider?.call() ?? ProfileLoginProvider.kakao,
        ),
        endFcmSessionProvider.overrideWithValue(() async {
          steps.add('stopPush');
          await onStopPush?.call();
        }),
        startFcmRegistrationProvider.overrideWithValue(() async {
          steps.add('startPush');
        }),
      ],
    );
    router = GoRouter(
      initialLocation: '/me/account',
      routes: [
        GoRoute(
          path: '/me',
          builder: (_, _) => const Scaffold(body: Text('ME')),
          routes: [
            GoRoute(
              path: 'account',
              builder: (_, _) => const ProfileAccountScreen(),
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (_, _) => const Scaffold(body: Text('LOGIN')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> confirm(WidgetTester tester, String tile, String label) async {
    await tester.tap(find.byKey(Key(tile)));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(Dialog), matching: find.text(label)),
    );
    await tester.pump();
  }

  Future<void> logout(WidgetTester tester) =>
      confirm(tester, 'logout-tile', '로그아웃');
  Future<void> deleteAccount(WidgetTester tester) =>
      confirm(tester, 'delete-account-tile', '회원 탈퇴');

  testWidgets('로그아웃하면 푸시를 끊고 이전 데이터를 버린 뒤 로그인으로 간다', (tester) async {
    await pumpAccount(
      tester,
      onLogout: () async => steps.add('logout'),
      // 푸시를 끊지 못해도 로그아웃은 된다.
      onStopPush: () async => throw Exception('Firebase 없음'),
    );
    final session = container.read(accountSessionProvider);

    await logout(tester);
    await tester.pumpAndSettle();

    expect(find.text('LOGIN'), findsOneWidget);
    expect(steps, ['stopPush', 'logout']);
    expect(tokenStorage.refreshToken, isNull);
    expect(container.read(accountSessionProvider), session + 1);
    // 로그아웃은 카카오 연결을 끊지 않는다.
    expect(kakao.unlinkCount, 0);
  });

  testWidgets('로그아웃하지 못하면 알려 주고 그대로 쓸 수 있게 되돌린다', (tester) async {
    await pumpAccount(tester, onLogout: () async => throw Exception('연결 없음'));

    await logout(tester);
    await tester.pumpAndSettle();

    expect(find.text(_logoutFailed), findsOneWidget);
    expect(find.byType(ProfileAccountScreen), findsOneWidget);
    expect(steps, ['stopPush', 'startPush']);
    expect(tokenStorage.refreshToken, 'refresh');
  });

  testWidgets('스스로 로그아웃하는 동안 난 401은 만료로 알리지 않는다', (tester) async {
    await pumpAccount(
      tester,
      onLogout: () async => container
          .read(sessionEndProvider.notifier)
          .report(SessionEndReason.expired),
    );
    final reasons = <SessionEndReason?>[];
    container.listen(sessionEndProvider, (_, next) => reasons.add(next));

    await logout(tester);
    await tester.pumpAndSettle();

    expect(find.text('LOGIN'), findsOneWidget);
    expect(reasons, isEmpty);
  });

  testWidgets('카카오로 가입한 사람이 탈퇴하면 카카오 연결도 한 번 끊는다', (tester) async {
    kakao = FakeKakaoAuthRepository(onUnlink: () async => steps.add('unlink'));
    await pumpAccount(tester);

    await deleteAccount(tester);
    await tester.pumpAndSettle();

    expect(find.text('LOGIN'), findsOneWidget);
    // 서버 탈퇴가 끝난 다음에만 끊는다.
    expect(steps, ['stopPush', 'withdraw', 'unlink']);
    expect(kakao.unlinkCount, 1);
    expect(tokenStorage.refreshToken, isNull);
  });

  testWidgets('카카오 연결을 끊지 못해도 탈퇴는 끝난 것으로 보인다', (tester) async {
    kakao = FakeKakaoAuthRepository(
      onUnlink: () async => throw Exception('카카오 토큰 만료'),
    );
    await pumpAccount(tester);

    await deleteAccount(tester);
    await tester.pumpAndSettle();

    expect(find.text('LOGIN'), findsOneWidget);
    expect(find.text(_deleteFailed), findsNothing);
    expect(kakao.unlinkCount, 1);
  });

  testWidgets('카카오가 답하지 않으면 3초까지만 기다린다', (tester) async {
    kakao = FakeKakaoAuthRepository(onUnlink: () => Completer<void>().future);
    await pumpAccount(tester);

    await deleteAccount(tester);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('LOGIN'), findsOneWidget);
    expect(find.text(_deleteFailed), findsNothing);
  });

  testWidgets('기기 토큰을 지우지 못해도 이미 끝난 탈퇴를 실패로 보이지 않는다', (tester) async {
    tokenStorage.clearError = Exception('저장소 오류');
    await pumpAccount(tester);

    await deleteAccount(tester);
    await tester.pumpAndSettle();

    expect(find.text('LOGIN'), findsOneWidget);
    expect(find.text(_deleteFailed), findsNothing);
  });

  for (final (name, provider)
      in <(String, Future<ProfileLoginProvider> Function())>[
        ('Apple로 가입한 사람', () async => ProfileLoginProvider.apple),
        ('로그인 방법을 불러오지 못한 사람', () async => throw Exception('연결 없음')),
      ]) {
    testWidgets('$name은 카카오 연결을 끊지 않고 탈퇴한다', (tester) async {
      await pumpAccount(tester, provider: provider);

      await deleteAccount(tester);
      await tester.pumpAndSettle();

      expect(find.text('LOGIN'), findsOneWidget);
      expect(steps, ['stopPush', 'withdraw']);
      expect(kakao.unlinkCount, 0);
    });
  }

  testWidgets('탈퇴하지 못하면 로그인과 카카오 연결, 푸시를 그대로 둔다', (tester) async {
    profile = _ProfileRepository(() async => throw Exception('서버 오류'));
    await pumpAccount(tester);

    await deleteAccount(tester);
    await tester.pumpAndSettle();

    expect(find.text(_deleteFailed), findsOneWidget);
    expect(find.byType(ProfileAccountScreen), findsOneWidget);
    expect(kakao.unlinkCount, 0);
    expect(tokenStorage.refreshToken, 'refresh');
    expect(steps, ['stopPush', 'startPush']);
  });

  testWidgets('탈퇴하는 동안 화면을 떠나도 끝까지 마치고 로그인으로 간다', (tester) async {
    final withdrawal = Completer<void>();
    profile = _ProfileRepository(() => withdrawal.future);
    await pumpAccount(tester);

    await deleteAccount(tester);
    await tester.pump(const Duration(milliseconds: 500));
    router.go('/me');
    // 떠난 화면에는 진행 표시가 없으므로 전환이 끝날 때까지 기다릴 수 있다.
    await tester.pumpAndSettle();
    expect(find.text('ME'), findsOneWidget);

    withdrawal.complete();
    await tester.pumpAndSettle();

    expect(find.text('LOGIN'), findsOneWidget);
    expect(kakao.unlinkCount, 1);
    expect(tokenStorage.refreshToken, isNull);
    expect(tester.takeException(), isNull);
  });
}

final class _ProfileRepository implements ProfileRepository {
  _ProfileRepository(this._onWithdraw);

  final Future<void> Function() _onWithdraw;

  @override
  Future<ProfileOverview> getMyProfile() async => ProfileOverview(
    id: 'u-1',
    nickname: '푸른하늘',
    createdAt: DateTime(2026, 7),
    photoCount: 0,
    matchCount: 0,
    receivedPostcardCount: 0,
  );

  @override
  Future<void> withdrawMyAccount() => _onWithdraw();
}
