import 'dart:io';

import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/storage/token_storage_provider.dart';
import 'package:dalm/core/widgets/dalm_bottom_navigation_bar.dart';
import 'package:dalm/features/moment/data/providers/moment_data_providers.dart';
import 'package:dalm/features/moment/domain/entities/moment_page.dart';
import 'package:dalm/features/moment/domain/entities/monthly_moment_summary.dart';
import 'package:dalm/features/profile/data/providers/profile_data_providers.dart';
import 'package:dalm/features/profile/domain/entities/profile_overview.dart';
import 'package:dalm/features/profile/domain/repositories/profile_repository.dart';
import 'package:dalm/features/profile/presentation/routes/profile_routes.dart';
import 'package:dalm/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:dalm/features/profile/presentation/views/profile_screen.dart';
import 'package:dalm/features/profile/presentation/widgets/main/profile_month_carousel.dart';
import 'package:dalm/l10n/app_language.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';
import 'package:dalm/l10n/l10n.dart';

void main() {
  testWidgets('나 탭에 이름, 이번 달 카드, 기록 수를 표시한다', (tester) async {
    await tester.pumpWidget(
      _app(child: const MaterialApp(home: ProfileScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppBar), findsNothing);
    expect(find.text('DALM'), findsNothing);
    expect(find.text('나의 시선'), findsNothing);
    expect(find.text('평행한 여행자 02'), findsOneWidget);
    expect(find.text('2026년 8월부터 기록 중'), findsOneWidget);
    expect(find.text('설정'), findsNothing);
    expect(find.byKey(const Key('profile-avatar')), findsOneWidget);
    // 이름은 달 카드 아래, 기록 수 바로 위에 온다.
    expect(
      tester.getTopLeft(find.byKey(const Key('profile-nickname'))).dy,
      greaterThan(
        tester
            .getBottomLeft(find.byKey(const Key('profile-month-carousel')))
            .dy,
      ),
    );
    expect(find.text('23'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('받은 엽서'), findsOneWidget);
    expect(find.text('8월'), findsOneWidget);
    expect(find.text('기록이 쌓이면\n나의 시선을 분석해드려요.'), findsOneWidget);
    // 기록한 장면은 숫자 칸에만 있고 아래 줄로 다시 나오지 않는다.
    expect(find.text('기록한 장면'), findsOneWidget);
    expect(find.text('23장'), findsNothing);
    expect(find.text('개인정보 및 안전'), findsOneWidget);
    expect(find.text('이번 달 기록'), findsNothing);
    // 계정과 상관없는 설정은 나 탭에 바로 나와 있다.
    expect(find.text('알림 설정'), findsOneWidget);
    expect(find.text('앱 정보'), findsOneWidget);
    expect(find.text('로그아웃'), findsNothing);
  });

  // 서버는 2~20자 닉네임을 받는다. 가장 좁은 화면에서도 한 줄로 줄여 보여 준다.
  for (final (locale, nickname) in [
    (const Locale('ko'), '노을빛골목을걷는여행자와고양이다람쥐99'),
    (const Locale('en'), 'Midnight Lighthouse9'),
    (const Locale('ja'), '夕焼けがにじむ路地を歩く旅人と猫の九十九'),
  ]) {
    testWidgets('${locale.languageCode}: 20자 닉네임도 좁은 화면에서 한 줄로 줄여 보여 준다', (
      tester,
    ) async {
      expect(nickname.length, 20);
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        _app(
          nickname: nickname,
          child: MaterialApp(
            locale: locale,
            supportedLocales: dalmSupportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const ProfileScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final name = find.byKey(const Key('profile-nickname'));
      expect(find.text(nickname), findsOneWidget);
      expect(tester.getRect(name).right, lessThanOrEqualTo(320));
      expect(tester.getSize(name).height, lessThan(40));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('프로필을 누르면 계정 화면으로 이동한다', (tester) async {
    final router = _router({ProfileRouteLocations.accountSettings: 'SETTINGS'});
    addTearDown(router.dispose);

    await tester.pumpWidget(
      _app(child: MaterialApp.router(routerConfig: router)),
    );
    await tester.pumpAndSettle();

    // 프로필 줄은 화면 아래쪽에 있어 보이게 올린 뒤 누른다.
    await tester.ensureVisible(find.byKey(const Key('profile-account-link')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile-account-link')));
    await tester.pumpAndSettle();

    expect(find.text('SETTINGS'), findsOneWidget);
  });

  testWidgets('작은 화면에서 끝까지 스크롤하면 아래 줄을 모두 누를 수 있다', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final router = GoRouter(
      initialLocation: AppRoutes.profile,
      routes: [
        GoRoute(
          path: AppRoutes.profile,
          builder: (_, _) => Scaffold(
            extendBody: true,
            body: const ProfileScreen(),
            bottomNavigationBar: DalmBottomNavigationBar(
              currentIndex: 3,
              onTap: (_) {},
            ),
          ),
        ),
        for (final path in [
          ProfileRouteLocations.notificationSettings,
          ProfileRouteLocations.privacySettings,
          ProfileRouteLocations.appInfo,
        ])
          GoRoute(
            path: path,
            builder: (_, _) => Scaffold(body: Text(path)),
          ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      _app(child: MaterialApp.router(routerConfig: router)),
    );
    await tester.pumpAndSettle();

    for (final (key, path) in [
      (
        'notification-settings-tile',
        ProfileRouteLocations.notificationSettings,
      ),
      ('privacy-settings-tile', ProfileRouteLocations.privacySettings),
      ('app-info-tile', ProfileRouteLocations.appInfo),
    ]) {
      await tester.drag(
        find.byKey(const Key('profile-scroll-view')),
        const Offset(0, -1000),
      );
      await tester.pumpAndSettle();
      final tile = find.byKey(Key(key));
      expect(
        tester.getBottomLeft(tile).dy,
        lessThan(tester.getTopLeft(find.byType(DalmBottomNavigationBar)).dy),
      );
      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(find.text(path), findsOneWidget);
      router.go(AppRoutes.profile);
      await tester.pumpAndSettle();
    }
  });

  testWidgets('언어 줄에서 고른 언어를 저장하고 줄에 그 언어 이름을 적는다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      _app(child: const MaterialApp(home: ProfileScreen())),
    );
    await tester.pumpAndSettle();

    final tile = find.byKey(const Key('language-settings-tile'));
    await tester.scrollUntilVisible(
      tile,
      200,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('profile-scroll-view')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(
      find.descendant(of: tile, matching: find.text('기기 설정')),
      findsOneWidget,
    );

    await tester.tap(tile);
    await tester.pumpAndSettle();
    for (final name in ['기기 설정 따르기', '한국어', 'English', '日本語']) {
      expect(find.text(name), findsOneWidget);
    }
    // 지금 고른 줄(기기 설정)에만 표시가 있다.
    expect(
      find.descendant(
        of: find.byKey(const Key('language-system')),
        matching: find.byIcon(CupertinoIcons.checkmark_alt),
      ),
      findsOneWidget,
    );
    expect(find.byIcon(CupertinoIcons.checkmark_alt), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(ProfileScreen)),
    );
    expect(container.read(appLanguageProvider), AppLanguage.en);
    expect(find.text('English'), findsOneWidget);
    expect(find.byKey(const Key('language-en')), findsNothing);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString(AppLanguagePreferences.key), 'en');
  });

  testWidgets('시선을 읽은 달은 가장 많이 담은 장면을 카드에 적고 상세로 이동한다', (tester) async {
    final router = _router({ProfileRouteLocations.insight: 'INSIGHT'});
    addTearDown(router.dispose);

    await tester.pumpWidget(
      _app(
        summary: _augustSummary,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('8월'), findsOneWidget);
    expect(find.text('공간 장면을\n가장 자주 담았어요.'), findsOneWidget);
    expect(find.text('사진 23장 · 공간 70%'), findsOneWidget);
    expect(find.text('7월'), findsOneWidget);
    expect(find.text('남긴 장면이 없어요.'), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.arrow_right), findsOneWidget);
    expect(
      tester.widget<InkWell>(find.byKey(const Key('month-card-2026-07'))).onTap,
      isNull,
    );
    expect(find.textContaining('#'), findsNothing);
    expect(find.text('기록이 쌓이면\n나의 시선을 분석해드려요.'), findsNothing);

    await tester.tap(find.byIcon(CupertinoIcons.arrow_right));
    await tester.pumpAndSettle();

    expect(find.text('INSIGHT'), findsOneWidget);
  });

  testWidgets('가입한 달까지 지난 달 카드를 이어서 보여 주고 그 달의 상세로 이동한다', (tester) async {
    String? openedMonth;
    final router = GoRouter(
      initialLocation: AppRoutes.profile,
      routes: [
        GoRoute(
          path: AppRoutes.profile,
          builder: (_, _) => const ProfileScreen(),
        ),
        GoRoute(
          path: ProfileRouteLocations.insight,
          builder: (_, state) {
            openedMonth = state.uri.queryParameters['month'];
            return const Scaffold(body: Text('INSIGHT'));
          },
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      _app(
        joinedAt: DateTime(2026, 6, 15),
        summary: _augustSummary,
        pastSummaries: const {
          '2026-07': MonthlyMomentSummary(
            month: '2026-07',
            photoCount: 9,
            analyzedPhotoCount: 8,
            registrationHours: {},
            featureCounts: {
              'scene': {'골목': 6},
            },
          ),
          '2026-06': MonthlyMomentSummary(
            month: '2026-06',
            photoCount: 0,
            analyzedPhotoCount: 0,
            registrationHours: {},
            featureCounts: {},
          ),
        },
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('month-card-2026-08')), findsOneWidget);
    expect(find.text('골목 장면을\n가장 자주 담았어요.'), findsOneWidget);
    expect(find.text('사진 9장 · 골목 75%'), findsOneWidget);

    await tester.drag(
      find.byKey(const Key('profile-month-carousel')),
      const Offset(-400, 0),
    );
    await tester.pumpAndSettle();

    expect(find.text('6월'), findsOneWidget);
    expect(find.text('남긴 장면이 없어요.'), findsOneWidget);
    expect(find.byKey(const Key('month-card-2026-05')), findsNothing);

    await tester.tap(find.byKey(const Key('month-card-2026-07')));
    await tester.pumpAndSettle();

    expect(find.text('INSIGHT'), findsOneWidget);
    expect(openedMonth, '2026-07');
  });

  testWidgets('다시 불러오지 못해도 보던 기록 수와 이름을 지우지 않는다', (tester) async {
    await tester.pumpWidget(
      _app(child: const MaterialApp(home: ProfileScreen())),
    );
    await tester.pumpAndSettle();
    expect(find.text('23'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(ProfileScreen)),
    );
    final repository =
        container.read(profileRepositoryProvider) as _FakeProfileRepository;
    repository.fail = true;
    // 앱으로 돌아오거나 탭에 다시 들어올 때
    container.invalidate(profileViewModelProvider);
    await tester.pumpAndSettle();
    expect(find.text('23'), findsOneWidget);
    expect(find.text('—'), findsNothing);

    // 당겨서 새로고침. 직접 당겼으면 새로 받지 못했다고 알린다.
    expect(find.byType(SnackBar), findsNothing);
    await tester.fling(
      find.byKey(const Key('profile-scroll-view')),
      const Offset(0, 400),
      1000,
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('새로 불러오지 못했어요.'), findsOneWidget);
    expect(find.text('23'), findsOneWidget);
    expect(find.text('평행한 여행자 02'), findsOneWidget);
    expect(find.text('—'), findsNothing);
  });

  testWidgets('계정이 바뀐 뒤 불러오지 못하면 앞 계정의 이름과 기록 수를 보여 주지 않는다', (tester) async {
    var fail = false;
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          // 앱에서도 계정이 바뀌면 저장소가 새로 만들어진다.
          profileRepositoryProvider.overrideWith((ref) {
            ref.watch(accountSessionProvider);
            return _FakeProfileRepository(DateTime(2026, 8), '앞 사람')
              ..fail = fail;
          }),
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
    expect(find.text('앞 사람'), findsOneWidget);

    fail = true;
    ProviderScope.containerOf(tester.element(find.byType(ProfileScreen)))
        .read(accountSessionProvider.notifier)
        .reset();
    await tester.pumpAndSettle();

    expect(find.text('앞 사람'), findsNothing);
    expect(find.text('23'), findsNothing);
    expect(find.text('—'), findsNWidgets(3));
  });

  group('달 카드의 큰 글씨', () {
    setUpAll(() async {
      // 실제 글꼴로 줄이 어떻게 바뀌는지 본다.
      final loader = FontLoader(DalmTypography.pretendard);
      for (final weight in ['Regular', 'Bold']) {
        loader.addFont(
          File('assets/fonts/Pretendard-$weight.otf')
              .readAsBytes()
              .then((bytes) => ByteData.sublistView(bytes)),
        );
      }
      await loader.load();
    });

    Future<void> openAt(
      WidgetTester tester, {
      required Locale locale,
      required double scale,
      required MonthlyMomentSummary summary,
    }) async {
      // 카드 너비는 MediaQuery의 화면 너비로 정해져 화면 크기 자체를 바꾼다.
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(360, 640);
      addTearDown(tester.view.reset);
      // 앞에서 불러온 요약이 남지 않게 비우고 새로 연다.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        _app(
          summary: summary,
          child: MaterialApp(
            locale: locale,
            supportedLocales: dalmSupportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: Scaffold(
                  body: SingleChildScrollView(
                    child: ProfileMonthCarousel(
                      months: const ['2026-08'],
                      onOpen: (_) {},
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    final card = find.byKey(const Key('month-card-2026-08'));

    for (final locale in dalmSupportedLocales) {
      testWidgets('${locale.languageCode}: 두 배로 키워도 글이 잘리지 않는다', (
        tester,
      ) async {
        for (final summary in [
          _emptySummary,
          _longLabelSummary(locale.languageCode),
        ]) {
          for (final scale in [1.3, 1.5, 1.8, 2.0]) {
            await openAt(
              tester,
              locale: locale,
              scale: scale,
              summary: summary,
            );
            expect(tester.takeException(), isNull, reason: '$scale배');
            expect(find.bySubtype<Text>(), findsNWidgets(3));
            final area = tester.getRect(card);
            for (final text in find.bySubtype<Text>().evaluate()) {
              final box = tester.getRect(find.byWidget(text.widget));
              expect(box.top, greaterThanOrEqualTo(area.top + 18));
              expect(box.bottom, lessThanOrEqualTo(area.bottom - 18 + 0.01));
            }
          }
        }
      });
    }

    testWidgets('보통 크기에서는 카드 크기가 그대로다', (tester) async {
      for (final scale in [1.0, 1.3]) {
        await openAt(
          tester,
          locale: const Locale('ko'),
          scale: scale,
          summary: _emptySummary,
        );
        final size = tester.getSize(card);
        expect(size.width, closeTo(252, 0.01));
        expect(size.height, closeTo(252 * 1.26, 0.01));
      }
    });
  });
}

/// 서버가 주는 태그 중 가장 긴 이름을 담은 달.
MonthlyMomentSummary _longLabelSummary(String languageCode) =>
    MonthlyMomentSummary(
      month: '2026-08',
      photoCount: 31,
      analyzedPhotoCount: 31,
      registrationHours: const {},
      featureCounts: const {
        'objects': {'앉아 있는 사람': 31},
      },
      featureLabels: {
        'objects': {
          '앉아 있는 사람': ?const {
            'en': 'someone sitting',
            'ja': '座っている人',
          }[languageCode],
        },
      },
    );

Widget _app({
  required Widget child,
  DateTime? joinedAt,
  MonthlyMomentSummary summary = _emptySummary,
  Map<String, MonthlyMomentSummary> pastSummaries = const {},
  String nickname = '평행한 여행자 02',
}) {
  return ProviderScope(
    overrides: [
      profileRepositoryProvider.overrideWithValue(
        _FakeProfileRepository(joinedAt ?? DateTime(2026, 8), nickname),
      ),
      currentMonthMomentsProvider.overrideWith(
        (ref) async => const MomentPage(items: [], hasNext: false),
      ),
      currentMonthMomentSummaryProvider.overrideWith((ref) async => summary),
      monthMomentsProvider.overrideWith(
        (ref, month) async => const MomentPage(items: [], hasNext: false),
      ),
      monthMomentSummaryProvider.overrideWith(
        (ref, month) async => pastSummaries[month]!,
      ),
    ],
    child: child,
  );
}

GoRouter _router(Map<String, String> destinations) {
  return GoRouter(
    initialLocation: AppRoutes.profile,
    routes: [
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      for (final destination in destinations.entries)
        GoRoute(
          path: destination.key,
          builder: (context, state) => Scaffold(body: Text(destination.value)),
        ),
    ],
  );
}

final class _FakeProfileRepository implements ProfileRepository {
  _FakeProfileRepository(this.joinedAt, this.nickname);

  final DateTime joinedAt;
  final String nickname;
  bool fail = false;

  @override
  Future<ProfileOverview> getMyProfile() async {
    if (fail) throw StateError('연결 끊김');
    return ProfileOverview(
      id: 'profile-id',
      nickname: nickname,
      createdAt: joinedAt,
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

const _augustSummary = MonthlyMomentSummary(
  month: '2026-08',
  photoCount: 23,
  analyzedPhotoCount: 10,
  registrationHours: {18: 4},
  featureCounts: {
    'scene': {'공간': 7, '저녁빛': 5},
  },
);
