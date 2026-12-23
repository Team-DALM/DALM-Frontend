import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/features/moment/domain/entities/moment_status.dart';
import 'package:dalm/features/moment/domain/entities/moment_summary.dart';
import 'package:dalm/features/moment/domain/entities/monthly_moment_summary.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_scene_card.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_vision_stats.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_when_card.dart';
import 'package:dalm/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

MomentSummary _record(int day, {bool matched = false, int hour = 12}) =>
    MomentSummary(
      photoId: 'p$day-$hour',
      imageUrl: '',
      status: matched ? MomentStatus.matched : MomentStatus.expired,
      registeredAt: DateTime(2024, 2, day, hour),
    );

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: child,
      ),
    ),
  ),
);

void main() {
  final month = DateTime(2024, 2);
  // 1·2·3일 연속, 5일, 다른 달 하루. 2일이 발견으로 이어졌다.
  final records = [
    _record(1),
    _record(2, matched: true),
    _record(3),
    _record(5),
    MomentSummary(
      photoId: 'other',
      imageUrl: '',
      status: MomentStatus.matched,
      registeredAt: DateTime(2024, 3, 1, 12),
    ),
  ];

  testWidgets('그 달 기록으로 기록한 날, 가장 긴 연속, 발견한 순간을 센다', (tester) async {
    await _pump(tester, ProfileVisionStats(month: month, records: records));
    expect(find.text('4일'), findsOneWidget);
    expect(find.text('3일'), findsOneWidget);
    expect(find.text('1개'), findsOneWidget);
  });

  testWidgets('기록을 아직 못 불러왔으면 숫자 자리에 줄표를 쓴다', (tester) async {
    await _pump(tester, ProfileVisionStats(month: month));
    expect(find.text('—'), findsNWidgets(3));
  });

  // 2024년 2월 1일은 목요일이다.
  Finder topDots() => find.byWidgetPredicate(
    (widget) =>
        widget is DecoratedBox &&
        widget.decoration ==
            const BoxDecoration(
              color: DalmColors.textPrimary,
              shape: BoxShape.circle,
            ),
  );

  testWidgets('한 칸이 가장 많으면 요일과 때를 함께 적고 그 점만 먹색으로 찍는다', (tester) async {
    await _pump(
      tester,
      ProfileWhenCard(
        records: [
          _record(3, hour: 13),
          _record(10, hour: 17),
          _record(17, hour: 14),
          _record(1, hour: 8),
          _record(8, hour: 9),
          _record(4, hour: 18),
        ],
      ),
    );
    expect(find.text('토요일 오후에 가장 자주'), findsOneWidget);
    expect(find.text('점 하나가 사진 한 장이에요.'), findsOneWidget);
    expect(topDots(), findsNWidgets(3));
    expect(
      find.bySemanticsLabel('목요일 아침 2장, 토요일 오후 3장, 일요일 저녁 1장'),
      findsOneWidget,
    );
  });

  testWidgets('하루를 0·6·12·18시에서 나눈다', (tester) async {
    await _pump(
      tester,
      ProfileWhenCard(
        records: [
          for (final hour in [0, 5, 6, 11, 12, 17, 18, 23])
            _record(1, hour: hour),
        ],
      ),
    );
    expect(
      find.bySemanticsLabel('목요일 새벽 2장, 목요일 아침 2장, 목요일 오후 2장, 목요일 저녁 2장'),
      findsOneWidget,
    );
    // 때는 고르지만 모두 목요일이다.
    expect(find.text('목요일에 가장 자주'), findsOneWidget);
    expect(topDots(), findsNWidgets(8));
  });

  testWidgets('한 칸으로 말할 수 없으면 때만 말하고, 그것도 고르면 고르다고 한다', (tester) async {
    // 서버가 그 달로 고른 기록이면 기기 시각으로 다음 달이어도 센다.
    await _pump(tester, ProfileWhenCard(records: records));
    expect(find.text('오후에 가장 자주'), findsOneWidget);
    expect(topDots(), findsNWidgets(5));

    await _pump(
      tester,
      ProfileWhenCard(records: [_record(1), _record(2, hour: 8)]),
    );
    expect(find.text('정해진 때 없이 고르게'), findsOneWidget);
    expect(topDots(), findsNothing);
  });

  testWidgets('매일 저녁에 올린 달은 한 장 많은 요일을 앞세우지 않는다', (tester) async {
    await _pump(
      tester,
      ProfileWhenCard(
        records: [for (var day = 1; day <= 29; day++) _record(day, hour: 21)],
      ),
    );
    // 목요일만 다섯 번이고 나머지는 네 번이다.
    expect(find.text('저녁에 가장 자주'), findsOneWidget);
    expect(topDots(), findsNWidgets(29));
  });

  testWidgets('올린 사진이 없으면 표 대신 안내를 쓴다', (tester) async {
    await _pump(tester, ProfileWhenCard(records: const []));
    expect(find.text('아직 올린 사진이 없어요.'), findsOneWidget);
    expect(find.byType(Table), findsNothing);
  });

  for (final language in ['ko', 'en', 'ja']) {
    testWidgets('$language: 좁은 화면과 큰 글씨, 한 칸에 여러 장이어도 넘치지 않는다', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: Scaffold(
              body: SingleChildScrollView(
                child: SizedBox(
                  width: 280,
                  child: ProfileWhenCard(
                    records: [
                      for (final day in [3, 10, 17, 24]) ...[
                        _record(day, hour: 13),
                        _record(day, hour: 14),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(topDots(), findsNWidgets(8));
      final table = tester.getRect(find.byType(Table));
      expect(table.right, lessThanOrEqualTo(280.01));
      for (final dot in topDots().evaluate()) {
        final box = dot.renderObject! as RenderBox;
        final rect = box.localToGlobal(Offset.zero) & box.size;
        expect(table.contains(rect.topLeft), isTrue);
        expect(rect.right, lessThanOrEqualTo(280.01));
      }
      // 요일 이름끼리 겹치지 않는다.
      final names = tester
          .widgetList<Text>(
            find.descendant(
              of: find.byType(Table),
              matching: find.bySubtype<Text>(),
            ),
          )
          .take(7)
          .map((name) => tester.getRect(find.byWidget(name)))
          .toList();
      for (var i = 1; i < 7; i++) {
        expect(names[i].left, greaterThanOrEqualTo(names[i - 1].right - .5));
      }
    });
  }

  testWidgets('가장 많은 특징을 한 줄로 말하고 다섯 가지를 막대로 보여 준다', (tester) async {
    const features = [
      MonthlyFeatureCount(category: 'mood', tag: '차분한', label: '차분한', count: 8),
      MonthlyFeatureCount(category: 'scene', tag: '골목', label: '골목', count: 6),
      MonthlyFeatureCount(category: 'scene', tag: '강가', label: '강가', count: 4),
      MonthlyFeatureCount(category: 'mood', tag: '따뜻한', label: '따뜻한', count: 3),
      MonthlyFeatureCount(
        category: 'objects',
        tag: '노을빛',
        label: '노을빛',
        count: 2,
      ),
      MonthlyFeatureCount(
        category: 'objects',
        tag: '푸른빛',
        label: '푸른빛',
        count: 1,
      ),
    ];
    await _pump(
      tester,
      const ProfileSceneCard(features: features, analyzedPhotoCount: 12),
    );
    await tester.pumpAndSettle();
    expect(find.text('차분한 사진 8장'), findsOneWidget);
    expect(find.text('분석한 사진은 모두 12장이에요.'), findsOneWidget);
    expect(find.bySemanticsLabel('차분한 8장'), findsOneWidget);
    // 막대 길이는 분석한 사진 가운데 그 특징이 나온 몫이다.
    final widths = tester
        .widgetList<FractionallySizedBox>(find.byType(FractionallySizedBox))
        .map((bar) => bar.widthFactor!)
        .toList();
    expect(widths, hasLength(5));
    expect(widths.first, closeTo(8 / 12, .001));
    expect(widths.last, closeTo(2 / 12, .001));
    for (final label in ['골목', '강가', '따뜻한', '노을빛']) {
      expect(find.text(label), findsOneWidget);
    }
    // 여섯 번째부터는 보이지 않는다.
    expect(find.text('푸른빛'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('분석된 특징이 없으면 막대 대신 안내를 쓴다', (tester) async {
    await _pump(
      tester,
      const ProfileSceneCard(features: [], analyzedPhotoCount: 0),
    );
    expect(find.text('분석된 이미지 특징이 아직 없어요.'), findsOneWidget);
    expect(find.byType(FractionallySizedBox), findsNothing);
  });
}
