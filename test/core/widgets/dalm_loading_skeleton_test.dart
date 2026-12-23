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
}
