import 'package:dalm/core/widgets/dalm_loading_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('각 화면의 스켈레톤은 작은 화면에서 로딩 안내를 제공한다', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 520);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final semantics = tester.ensureSemantics();

    for (final layout in DalmLoadingLayout.values) {
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: DalmLoadingSkeleton(layout))),
      );
      expect(find.bySemanticsLabel('불러오는 중'), findsOneWidget);
      expect(find.byType(DalmSkeletonBlock), findsWidgets);
      expect(tester.takeException(), isNull, reason: layout.name);
    }
    semantics.dispose();
  });

  testWidgets('주고받은 엽서 스켈레톤의 사진은 다 불러온 화면과 같은 크기다', (tester) async {
    // 17 Pro 폭. 다 불러온 화면의 사진도 155×207이다(postcard_archive_test).
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 874);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DalmLoadingSkeleton(DalmLoadingLayout.postcardThread),
        ),
      ),
    );
    final photos = find.byType(AspectRatio);
    for (final photo in [photos.at(0), photos.at(1)]) {
      expect(tester.getSize(photo).width, closeTo(155, 0.01));
      expect(tester.getSize(photo).height, closeTo(155 * 4 / 3, 0.01));
    }
    expect(
      tester.getTopLeft(photos.at(0)).dx,
      closeTo(20 + 22, 0.01),
      reason: '화면 가장자리 20 + 사진 양옆 22',
    );
  });
}
