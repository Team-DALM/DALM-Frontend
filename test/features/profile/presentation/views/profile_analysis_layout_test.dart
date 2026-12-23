import 'package:dalm/features/moment/domain/entities/monthly_moment_summary.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_scene_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('좁은 카드에서도 긴 특징 이름과 점수가 영역 안에 표시된다', (tester) async {
    const label = '햇살이 길게 들어오는 따뜻한 골목의 풍경';
    const features = [
      MonthlyFeatureCount(
        category: 'scene',
        tag: label,
        label: label,
        count: 2,
      ),
      MonthlyFeatureCount(category: 'mood', tag: label, label: label, count: 1),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: const Scaffold(
            body: SizedBox(
              width: 272,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    ProfileSceneCard(features: features, analyzedPhotoCount: 3),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // 큰 한 줄과 막대마다의 이름·장수가 모두 영역 안에 있어야 한다.
    for (final finder in [
      find.text('2장'),
      find.text('1장'),
      find.text(label),
      find.text('$label 사진 2장'),
    ]) {
      expect(finder, findsWidgets);
      for (final element in finder.evaluate()) {
        final box = element.renderObject! as RenderBox;
        expect(
          box.localToGlobal(Offset(box.size.width, 0)).dx,
          lessThanOrEqualTo(272),
        );
      }
    }
  });
}
