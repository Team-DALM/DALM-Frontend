import 'package:dalm/core/widgets/dalm_progress_indicator.dart';
import 'package:dalm/features/home/domain/entities/home_searching_moment.dart';
import 'package:dalm/features/home/presentation/widgets/home_searching_moment_card.dart';
import 'package:dalm/features/home/presentation/widgets/home_searching_moment_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> showSection(
    WidgetTester tester, {
    double width = 350,
    double scale = 1,
    String? title = '물빛에 비친 겨울',
    int? days = 6,
    ValueChanged<String>? onTap,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: SizedBox(
              width: width,
              child: HomeSearchingMomentSection(
                moments: [
                  HomeSearchingMoment(
                    id: 'sea',
                    imageUrl: 'https://example.com/sea.jpg',
                    aiTitle: title,
                    registeredAt: DateTime(2026, 12, 11),
                    searchExpiresAt: null,
                    remainingDays: days,
                  ),
                ],
                onMomentTap: onTap ?? (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('기본 높이 128에 사진과 탐색 일차를 표시하고 탭을 전달한다', (tester) async {
    String? selected;
    await showSection(tester, onTap: (id) => selected = id);
    expect(tester.getSize(find.byType(HomeSearchingMomentCard)).height, 128);
    expect(tester.getSize(find.byType(Image)), const Size(88, 110));
    expect(find.text('DEC 11  ·  DAY 2'), findsOneWidget);
    expect(find.text('6일 남음'), findsOneWidget);
    expect(
      tester
          .widget<DalmProgressIndicator>(find.byType(DalmProgressIndicator))
          .currentDay,
      2,
    );
    await tester.tap(find.text('물빛에 비친 겨울'));
    expect(selected, 'sea');
  });

  testWidgets('작은 화면에서 확대된 긴 제목이 사진과 진행바를 밀어내지 않는다', (tester) async {
    await showSection(
      tester,
      width: 280,
      scale: 2,
      title: '저녁 무렵 수평선 너머로 사라지는 마지막 햇살',
      days: 1,
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(Image)), const Size(88, 110));
    expect(find.text('1일 남음'), findsOneWidget);
    expect(
      tester
          .widget<DalmProgressIndicator>(find.byType(DalmProgressIndicator))
          .currentDay,
      7,
    );
  });

  testWidgets('제목과 일수가 없으면 기본 문구만 표시한다', (tester) async {
    await showSection(tester, title: null, days: null);
    expect(find.text('닮은 순간을 찾고 있어요.'), findsOneWidget);
    expect(find.text('탐색 중'), findsOneWidget);
    expect(find.byType(DalmProgressIndicator), findsNothing);
  });
}
