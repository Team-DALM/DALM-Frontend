import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/features/profile/data/providers/profile_data_providers.dart';
import 'package:dalm/features/profile/domain/entities/profile_overview.dart';
import 'package:dalm/features/profile/domain/repositories/profile_repository.dart';
import 'package:dalm/features/profile/presentation/routes/profile_routes.dart';
import 'package:dalm/features/profile/presentation/views/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('프로필 화면에 시선 분석과 이번 달 기록을 표시한다', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileRepositoryProvider.overrideWithValue(_FakeProfileRepository()),
        ],
        child: const MaterialApp(home: ProfileScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('나의 시선'), findsOneWidget);
    expect(find.text('평행한 여행자 02'), findsOneWidget);
    expect(find.text('23'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('기록이 쌓이면 나의 시선을 분석해드려요.'), findsOneWidget);
    expect(find.text('이번 달 기록'), findsOneWidget);
    expect(find.text('알림 설정'), findsOneWidget);
  });

  testWidgets('알림 설정을 누르면 알림 설정 화면으로 이동한다', (tester) async {
    final router = GoRouter(
      initialLocation: AppRoutes.profile,
      routes: [
        GoRoute(
          path: AppRoutes.profile,
          builder: (context, state) => const ProfileScreen(),
        ),
        GoRoute(
          path: ProfileRouteLocations.notificationSettings,
          builder: (context, state) =>
              const Scaffold(body: Text('NOTIFICATION')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileRepositoryProvider.overrideWithValue(_FakeProfileRepository()),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const Key('notification-settings-tile')),
    );
    await tester.tap(find.byKey(const Key('notification-settings-tile')));
    await tester.pumpAndSettle();

    expect(find.text('NOTIFICATION'), findsOneWidget);
  });

  testWidgets('시선 분석 데이터가 있으면 완성 카드를 표시한다', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileRepositoryProvider.overrideWithValue(
            _FakeProfileRepository(withVision: true),
          ),
        ],
        child: const MaterialApp(home: ProfileScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('AUGUST · YOUR VISION'), findsOneWidget);
    expect(find.text('당신은 빛이 머무는\n조용한 공간을 자주 담았어요.'), findsOneWidget);
    expect(find.text('#공간'), findsOneWidget);
    expect(find.text('따뜻한 빛 68% · 대각선 구도 54%'), findsOneWidget);
    expect(find.byKey(const Key('vision-card')), findsOneWidget);
    expect(find.text('기록이 쌓이면 나의 시선을 분석해드려요.'), findsNothing);
  });
}

final class _FakeProfileRepository implements ProfileRepository {
  _FakeProfileRepository({this.withVision = false});

  final bool withVision;

  @override
  Future<ProfileOverview> getMyProfile() async {
    return ProfileOverview(
      id: 'profile-id',
      nickname: '평행한 여행자 02',
      createdAt: DateTime(2026, 8),
      photoCount: 23,
      matchCount: 6,
      receivedPostcardCount: 4,
      vision: withVision
          ? const ProfileVision(
              month: 'August',
              summary: '당신은 빛이 머무는\n조용한 공간을 자주 담았어요.',
              keywords: ['공간', '저녁빛', '비', '거리'],
              metrics: [
                ProfileVisionMetric(label: '따뜻한 빛', value: 68),
                ProfileVisionMetric(label: '대각선 구도', value: 54),
              ],
            )
          : null,
    );
  }

  @override
  Future<void> withdrawMyAccount() async {}
}
