import 'package:dalm/features/moment/domain/entities/moment_status.dart';
import 'package:dalm/features/moment/domain/entities/moment_summary.dart';
import 'package:dalm/features/moment/domain/entities/monthly_moment_summary.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_scene_card.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_time_card.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_vision_stats.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_weekday_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

MomentSummary _record(int day, {bool matched = false}) => MomentSummary(
  photoId: 'p$day',
  imageUrl: '',
  status: matched ? MomentStatus.matched : MomentStatus.expired,
  registeredAt: DateTime(2024, 2, day, 12),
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

  testWidgets('가장 많이 올린 시간을 디지털 시계로, 때별 장수를 한 줄로 보여 준다', (tester) async {
    await _pump(tester, const ProfileTimeCard(hours: {16: 5, 17: 4, 9: 3}));
    await tester.pumpAndSettle();
    expect(find.text('주로 오후에 기록했어요'), findsOneWidget);
    expect(find.text('16시부터 17시 사이에 5장을 올렸어요.'), findsOneWidget);
    expect(find.bySemanticsLabel('가장 자주 기록한 시간 16시, 5장'), findsOneWidget);
    expect(find.text('9장'), findsOneWidget);
    expect(find.text('3장'), findsOneWidget);
    expect(find.text('0장'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('자정 앞 시간은 다음 날 0시까지로 적는다', (tester) async {
    await _pump(tester, const ProfileTimeCard(hours: {23: 2}));
    await tester.pumpAndSettle();
    expect(find.text('23시부터 0시 사이에 2장을 올렸어요.'), findsOneWidget);
    expect(find.text('주로 저녁에 기록했어요'), findsOneWidget);
  });

  testWidgets('좁은 화면과 큰 글씨에서도 시계와 네 칸이 넘치지 않는다', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(2)),
          child: Scaffold(
            body: SizedBox(
              width: 272,
              child: SingleChildScrollView(
                child: ProfileTimeCard(hours: {16: 5, 17: 4, 9: 3}),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('시간 기록이 없으면 그래프 대신 안내를 쓴다', (tester) async {
    await _pump(tester, const ProfileTimeCard(hours: {}));
    expect(find.text('기록 없음'), findsOneWidget);
  });

  testWidgets('요일별로 세고 가장 많은 요일이 하나일 때만 적는다', (tester) async {
    // 2024년 2월 1·2·3·5일 = 목·금·토·월.
    await _pump(tester, ProfileWeekdayCard(month: month, records: records));
    await tester.pumpAndSettle();
    expect(find.textContaining('가장 많이'), findsNothing);
    await _pump(
      tester,
      ProfileWeekdayCard(month: month, records: [...records, _record(8)]),
    );
    await tester.pumpAndSettle();
    expect(find.text('목요일에 가장 많이'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('가장 많은 특징을 앞세우고 다음 네 가지를 아래 칸에 둔다', (tester) async {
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
    expect(find.text('8장'), findsOneWidget);
    expect(find.text('분석한 사진의 67%'), findsOneWidget);
    expect(
      find.bySemanticsLabel('가장 많이 담은 특징은 차분한, 8장, 분석한 사진의 67%'),
      findsOneWidget,
    );
    for (final label in ['골목', '강가', '따뜻한', '노을빛']) {
      expect(find.text(label), findsOneWidget);
    }
    // 여섯 번째부터는 보이지 않는다.
    expect(find.text('푸른빛'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('사물 갈래(objects)도 갈래 이름을 붙여 보여 준다', (tester) async {
    const features = [
      MonthlyFeatureCount(
        category: 'objects',
        tag: '커피',
        label: '커피',
        count: 3,
      ),
    ];
    await _pump(
      tester,
      const ProfileSceneCard(features: features, analyzedPhotoCount: 3),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('가장 많이 담은 특징은 커피 · 사물', findRichText: true),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
