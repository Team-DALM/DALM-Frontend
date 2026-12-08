import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/features/moment/data/providers/moment_data_providers.dart';
import 'package:dalm/features/moment/domain/entities/moment_page.dart';
import 'package:dalm/features/moment/domain/entities/monthly_moment_summary.dart';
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
          currentMonthMomentsProvider.overrideWith(
            (ref) async => const MomentPage(items: [], hasNext: false),
          ),
          currentMonthMomentSummaryProvider.overrideWith(
            (ref) async => _emptySummary,
          ),
        ],
        child: const MaterialApp(home: ProfileScreen()),
      ),
    );
    await tester.pumpAndSettle();

    final appTitle = tester.widget<Text>(find.text('DALM'));
    expect(appTitle.style?.fontSize, DalmTypography.title.fontSize);
    expect(appTitle.style?.fontWeight, DalmTypography.title.fontWeight);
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
          currentMonthMomentsProvider.overrideWith(
            (ref) async => const MomentPage(items: [], hasNext: false),
          ),
          currentMonthMomentSummaryProvider.overrideWith(
            (ref) async => _emptySummary,
          ),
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
          profileRepositoryProvider.overrideWithValue(_FakeProfileRepository()),
          currentMonthMomentsProvider.overrideWith(
            (ref) async => const MomentPage(items: [], hasNext: false),
          ),
          currentMonthMomentSummaryProvider.overrideWith(
            (ref) async => const MonthlyMomentSummary(
              month: '2026-08',
              photoCount: 23,
              analyzedPhotoCount: 10,
              registrationHours: {18: 4},
              featureCounts: {
                'scene': {'공간': 7, '저녁빛': 5},
              },
            ),
          ),
        ],
        child: const MaterialApp(home: ProfileScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('AUGUST · YOUR VISION'), findsOneWidget);
    expect(find.text('이번 달 10개의 순간에\n나만의 시선이 담겼어요.'), findsOneWidget);
    expect(find.text('#공간'), findsOneWidget);
    expect(find.text('공간 70% · 저녁빛 50%'), findsOneWidget);
    expect(find.byKey(const Key('vision-card')), findsOneWidget);
    expect(find.text('기록이 쌓이면 나의 시선을 분석해드려요.'), findsNothing);
  });
}

final class _FakeProfileRepository implements ProfileRepository {
  @override
  Future<ProfileOverview> getMyProfile() async {
    return ProfileOverview(
      id: 'profile-id',
      nickname: '평행한 여행자 02',
      createdAt: DateTime(2026, 8),
      photoCount: 23,
      matchCount: 6,
      receivedPostcardCount: 4,
    );
  }

  @override
  Future<void> withdrawMyAccount() async {}
}

const _emptySummary = MonthlyMomentSummary(
  month: '2026-08',
  photoCount: 0,
  analyzedPhotoCount: 0,
  registrationHours: {},
  featureCounts: {},
);
