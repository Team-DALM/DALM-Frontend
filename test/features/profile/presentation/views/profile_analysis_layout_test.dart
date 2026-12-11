import 'package:dalm/features/moment/domain/entities/monthly_moment_summary.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_composition_card.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_scene_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('좁은 카드에서도 긴 특징 이름과 점수가 영역 안에 표시된다', (tester) async {
    const label = '햇살이 길게 들어오는 따뜻한 골목의 풍경';
    const features = [
      MonthlyFeatureCount(category: 'scene', label: label, count: 2),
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
                    ProfileSceneCard(features: features),
                    ProfileCompositionCard(
                      features: features,
                      analyzedPhotoCount: 3,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    for (final text in ['2', '67%']) {
      expect(tester.getRect(find.text(text)).right, lessThan(272));
    }
  });
}
