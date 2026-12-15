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
    // 맨 위 큰 숫자 '2장'과 아래 칸의 긴 이름·'1장'이 모두 카드 안에 있어야 한다.
    expect(tester.getRect(find.text('2장')).right, lessThanOrEqualTo(272));
    expect(tester.getRect(find.text('1장')).right, lessThanOrEqualTo(272));
    expect(tester.getRect(find.text(label)).right, lessThanOrEqualTo(272));
    expect(
      tester
          .getRect(find.textContaining(label, findRichText: true).first)
          .right,
      lessThanOrEqualTo(272),
    );
  });
}
