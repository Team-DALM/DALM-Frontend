import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/core/storage/token_storage.dart';
import 'package:dalm/core/storage/token_storage_provider.dart';
import 'package:dalm/features/auth/data/providers/auth_data_providers.dart';
import 'package:dalm/features/auth/domain/repositories/auth_repository.dart';
import 'package:dalm/features/notification/presentation/providers/fcm_registration_providers.dart';
import 'package:dalm/features/postcard/data/postcard_draft_preferences.dart';
import 'package:dalm/features/profile/data/providers/profile_data_providers.dart';
import 'package:dalm/features/profile/domain/entities/profile_login_provider.dart';
import 'package:dalm/features/profile/domain/entities/profile_overview.dart';
import 'package:dalm/features/profile/domain/repositories/profile_repository.dart';
import 'package:dalm/features/profile/presentation/views/profile_account_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final label in ['로그아웃', '회원 탈퇴']) {
    testWidgets('$label하면 쓰다 만 엽서를 모두 지우고, 실패하면 남긴다', (tester) async {
      await PostcardDraftPreferences.save('match-1', '쓰다 만 엽서');
      final account = _Account()..fails = true;
      await _pump(tester, account);

      await _confirm(tester, label);
      expect((await PostcardDraftPreferences.read('match-1'))?.text, '쓰다 만 엽서');

      account.fails = false;
      await _confirm(tester, label);
      expect(find.text('LOGIN'), findsOneWidget);
      expect(await PostcardDraftPreferences.read('match-1'), isNull);
    });
  }
}

Future<void> _confirm(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).first);
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(of: find.byType(Dialog), matching: find.text(label)).last,
  );
  await tester.pumpAndSettle();
}

Future<void> _pump(WidgetTester tester, _Account account) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final router = GoRouter(
    initialLocation: '/account',
    routes: [
      GoRoute(
        path: '/account',
        builder: (_, _) => const ProfileAccountScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, _) => const Scaffold(body: Text('LOGIN')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(account),
        profileRepositoryProvider.overrideWithValue(account),
        profileLoginProviderProvider.overrideWith(
          (ref) async => ProfileLoginProvider.kakao,
        ),
        tokenStorageProvider.overrideWithValue(const _Tokens()),
        startFcmRegistrationProvider.overrideWithValue(() async {}),
        endFcmSessionProvider.overrideWithValue(() async {}),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

final class _Account implements AuthRepository, ProfileRepository {
  bool fails = false;

  @override
  Future<void> logout() async {
    if (fails) throw StateError('로그아웃 실패');
  }

  @override
  Future<void> withdrawMyAccount() async {
    if (fails) throw StateError('탈퇴 실패');
  }

  @override
  Future<ProfileOverview> getMyProfile() async => ProfileOverview(
    id: 'me',
    nickname: '평행한 여행자 02',
    createdAt: DateTime(2026, 8),
    photoCount: 0,
    matchCount: 0,
    receivedPostcardCount: 0,
  );

  @override
  Future<bool> loginWithApple(String identityToken) =>
      throw UnimplementedError();

  @override
  Future<bool> loginWithKakao(String kakaoAccessToken) =>
      throw UnimplementedError();
}

final class _Tokens implements TokenStorage {
  const _Tokens();

  @override
  Future<String?> readAccessToken() async => null;

  @override
  Future<String?> readRefreshToken() async => null;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {}

  @override
  Future<void> clearTokens() async {}
}
