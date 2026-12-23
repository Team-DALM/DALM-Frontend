import 'package:dalm/app/theme/dalm_theme.dart';
import 'package:dalm/features/home/domain/entities/home_overview.dart';
import 'package:dalm/features/home/domain/entities/home_searching_moment.dart';
import 'package:dalm/features/home/domain/entities/home_today_photo.dart';
import 'package:dalm/features/home/presentation/widgets/home_content.dart';
import 'package:dalm/features/home/presentation/widgets/home_today_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<String> taps;
  setUp(() => taps = []);
  Future<void> show(
    WidgetTester tester, {
    int count = 6,
    bool hasRemainingDays = true,
    bool matched = false,
    HomeTodayPhoto? uploaded,
    bool viewed = false,
    double width = 390,
    double scale = 1,
  }) async {
    await tester.binding.setSurfaceSize(Size(width, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final now = DateTime.now();
    final today = matched
        ? HomeTodayPhoto(
            id: 'today',
            imageUrl: 'https://example.com/today',
            status: HomeTodayPhotoStatus.matched,
            registeredAt: now,
            match: HomeTodayMatch(
              matchId: 'pair',
              partnerImageUrl: 'https://example.com/partner',
              matchedAt: now,
            ),
          )
        : uploaded;
    final home = HomeOverview(
      canRegister: today == null,
      todayPhoto: today,
      recentMatch: null,
      unviewedMatchCount: 0,
      searchingMoments: [
        for (int i = matched ? 0 : 1; i <= count; i++)
          HomeSearchingMoment(
            id: i == 0 ? 'today' : '$i',
            imageUrl: 'https://example.com/$i',
            aiTitle: '사진 $i',
            registeredAt: now.subtract(Duration(days: i)),
            searchExpiresAt: null,
            remainingDays: hasRemainingDays ? 7 - i : null,
          ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: DalmTheme.light,
        home: Scaffold(
          body: MediaQuery(
            data: MediaQueryData(
              size: Size(width, 844),
              textScaler: TextScaler.linear(scale),
            ),
            child: HomeContent(
              home: home,
              hasUnread: false,
              onNotifications: () => taps.add('bell'),
              onAllMoments: () => taps.add('all'),
              todayMatchViewed: viewed,
              onRefresh: () async {},
              onPhotoUpload: () => taps.add('add'),
              onMatchTap: taps.add,
              onSearchingMomentTap: taps.add,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('오늘 탐색 중인 사진은 상태와 남은 일수 없이 제목에서 상세로 이동한다', (tester) async {
    await show(
      tester,
      count: 0,
      uploaded: HomeTodayPhoto(
        id: 'today',
        imageUrl: 'https://example.com/today',
        status: HomeTodayPhotoStatus.searching,
        registeredAt: DateTime.now(),
        aiTitle: '구름 걸린 성곽',
        remainingDays: 7,
      ),
    );
    expect(find.text('닮은 순간을 찾는 중'), findsNothing);
    expect(find.text('7일 남음'), findsNothing);
    await tester.tap(find.text('구름 걸린 성곽'));
    expect(taps, ['today']);
  });

  testWidgets('오늘 사진 아래에 보여 줄 것이 없으면 오늘 사진이 화면을 채운다', (tester) async {
    final today = HomeTodayPhoto(
      id: 'today',
      imageUrl: 'https://example.com/today',
      status: HomeTodayPhotoStatus.rejected,
      registeredAt: DateTime.now(),
      rejectionCode: 'TOO_DARK',
    );
    double heroHeight() => tester.getSize(find.byType(PageView)).height;

    // 탐색 중인 다른 순간도, 최근 매칭도 없다: 아래 여백(22)만 남기고 채운다.
    await show(tester, count: 0, uploaded: today);
    expect(heroHeight(), 844 - 22);
    expect(find.text('탐색 중인 순간'), findsNothing);

    // 아래에 탐색 중인 순간이 있으면 평소 높이로 돌아간다.
    await show(tester, count: 2, uploaded: today);
    expect(heroHeight(), closeTo(844 * .515, .01));
    expect(find.text('탐색 중인 순간'), findsOneWidget);
  });

  testWidgets('남은 일수가 없을 때도 아코디언에 탐색 문구를 표시하지 않는다', (tester) async {
    await show(tester, count: 2, hasRemainingDays: false);
    expect(find.text('탐색 중인 순간'), findsOneWidget);
    expect(find.text('닮은 순간을 찾는 중'), findsNothing);
    expect(find.textContaining('일 남음'), findsNothing);
  });

  testWidgets('오늘 사진 없이 등록하고 6번째 사진을 펼쳐서 크게 본다', (tester) async {
    await show(tester);
    await tester.tap(find.text('오늘 사진 올리기'));
    expect(taps, ['add']);
    final last = find.byKey(const ValueKey('6'));
    await tester.ensureVisible(last);
    await tester.pumpAndSettle();
    final before = tester.getSize(last).width;
    await tester.tap(last);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 170));
    expect(tester.getSize(last).width, greaterThan(before));
    await tester.pumpAndSettle();
    expect(find.text('1일 남음'), findsOneWidget);
    expect(find.text('닮은 순간을 찾는 중'), findsNothing);
    await tester.tap(last);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<PreviousPhotoSlide>(find.byType(PreviousPhotoSlide))
          .photo
          .id,
      '6',
    );
    await tester.tap(find.text('사진 6'));
    expect(taps, ['add', '6']);
    await tester.drag(find.byType(PageView), const Offset(320, 0));
    await tester.pumpAndSettle();
    expect(find.text('2일 남음'), findsOneWidget);
    expect(find.text('닮은 순간을 찾는 중'), findsNothing);
    await show(tester, count: 2);
    expect(find.text('오늘 사진 올리기'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('오늘 사진과 7번째 항목을 제외하고 공개 전후에 맞는 버튼을 보여준다', (tester) async {
    await show(tester, count: 7, matched: true);
    expect(find.byKey(const ValueKey('today')), findsNothing);
    expect(find.byKey(const ValueKey('7')), findsNothing);
    expect(find.text('6'), findsOneWidget);
    expect(find.byType(ImageFiltered), findsOneWidget);
    await tester.tap(find.text('닮은 순간 열기'));
    expect(taps, ['pair']);
    await show(tester, matched: true, viewed: true);
    expect(find.byType(ImageFiltered), findsNothing);
    final button = find.ancestor(
      of: find.text('두 사진이 닮은 이유'),
      matching: find.byWidgetPredicate((widget) => widget is FilledButton),
    );
    final size = tester.getSize(button);
    expect(size.width, lessThan(210));
    expect(size.height, greaterThanOrEqualTo(48));
    await tester.tap(find.text('두 사진이 닮은 이유'));
    await tester.tap(find.text('모두 보기'));
    expect(taps, ['pair', 'pair', 'all']);
  });

  testWidgets('작은 화면과 확대 글자에서 0~6장을 표시한다', (tester) async {
    for (var i = 0; i <= 6; i++) {
      await show(tester, count: i, width: 320, scale: 1.6);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('오늘 사진이 없으면 날짜와 요일, 질문, 올리기 버튼을 왼쪽에 맞춰 보여 준다', (tester) async {
    await show(tester);
    final now = DateTime.now();
    final weekday = '월화수목금토일'[now.weekday - 1];
    final date = find.text('${now.month}월 ${now.day}일 $weekday요일');
    final prompt = find.text('오늘은 어떤 장면을\n남기고 싶나요?');
    final button = find.widgetWithText(FilledButton, '오늘 사진 올리기');
    expect(tester.getTopLeft(date).dx, tester.getTopLeft(prompt).dx);
    expect(tester.getTopLeft(button).dx, tester.getTopLeft(prompt).dx);
    expect(tester.getSize(button).height, greaterThanOrEqualTo(52));
    expect(tester.widget<Text>(prompt).style?.fontFamily, 'Pretendard');
  });

  testWidgets('글씨를 두 배로 키워도 사진 올리기 단추가 처음부터 보인다', (tester) async {
    for (final width in [360.0, 390.0]) {
      await show(tester, count: 2, width: width, scale: 2);
      final button = find.text('오늘 사진 올리기');
      expect(
        tester.getRect(button).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(PageView)).bottom),
      );
      await tester.tap(button);
    }
    expect(taps, ['add', 'add']);
  });
}
