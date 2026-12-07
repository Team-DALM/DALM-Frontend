import 'package:dalm/core/widgets/dalm_progress_indicator.dart';
import 'package:dalm/features/moment/domain/entities/moment_status.dart';
import 'package:dalm/features/moment/domain/entities/moment_summary.dart';
import 'package:dalm/features/moment/presentation/widgets/moment_searching_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('좁은 화면에서 썸네일 폭을 92로 유지하고 탐색 진행을 표시한다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 272,
              child: MomentSearchingCard(
                moment: MomentSummary(
                  photoId: 'photo-1',
                  imageUrl: 'https://example.com/photo.jpg',
                  status: MomentStatus.searching,
                  registeredAt: DateTime.utc(2026, 12, 7),
                  remainingDays: 4,
                  aiTitle: '비가 그친 골목에 오래 머물던 조용한 저녁의 빛',
                ),
                onTap: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(Image)), const Size(92, 115));
    expect(tester.getSize(find.byType(MomentSearchingCard)).height, 135);
    expect(find.text('4일 남음'), findsOneWidget);
    expect(
      tester
          .widget<DalmProgressIndicator>(find.byType(DalmProgressIndicator))
          .currentDay,
      4,
    );
    expect(tester.takeException(), isNull);
  });
}
