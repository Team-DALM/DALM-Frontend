import 'package:dalm/features/moment/domain/entities/moment_status.dart';
import 'package:dalm/features/moment/domain/entities/moment_summary.dart';
import 'package:dalm/features/moment/presentation/widgets/moment_matched_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('엽서 상태를 구분하고 카드 탭을 전달한다', (tester) async {
    final cases = <MomentPostcardStatus?, String>{
      MomentPostcardStatus.received: '새 엽서가 도착했어요',
      MomentPostcardStatus.sent: '내가 엽서를 보냈어요',
      MomentPostcardStatus.notSent: '엽서 한 장을 건네보세요',
      MomentPostcardStatus.waiting: '상대의 엽서를 기다리는 중',
      MomentPostcardStatus.receivedRead: '받은 엽서를 보관했어요',
      null: '엽서를 확인해 보세요',
    };
    for (final entry in cases.entries) {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 343,
              child: MomentMatchedCard(
                moment: MomentSummary(
                  photoId: 'photo-1',
                  imageUrl: 'https://example.com/photo.jpg',
                  status: MomentStatus.matched,
                  registeredAt: DateTime.now(),
                  matchedAt: DateTime.now(),
                  matchId: 'match-1',
                  aiTitle: '같은 방향을 바라본 두 장면',
                  postcardStatus: entry.key,
                ),
                onTap: () => tapped = true,
              ),
            ),
          ),
        ),
      );
      expect(find.text(entry.value), findsOneWidget);
      expect(find.textContaining('TODAY'), findsOneWidget);
      await tester.tap(find.text('평행한 순간 보기'));
      expect(tapped, isTrue);
      expect(tester.takeException(), isNull);
    }
  });
}
