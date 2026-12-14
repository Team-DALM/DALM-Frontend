import 'dart:convert';
import 'dart:io';

import 'package:dalm/features/photo/presentation/views/photo_record_screen.dart';
import 'package:dalm/core/widgets/dalm_button.dart';
import 'package:dalm/core/widgets/dalm_progress_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tempDirectory;
  late File imageFile;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp('dalm_record_test_');
    imageFile = File('${tempDirectory.path}${Platform.pathSeparator}photo.png');
    await imageFile.writeAsBytes(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
      ),
    );
  });

  tearDown(() async {
    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  testWidgets('사진 분석 완료 화면을 표시한다', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        home: PhotoRecordScreen(
          imagePath: imageFile.path,
          photoId: 'test-photo-id',
          deleteImageOnDispose: false,
        ),
      ),
    );
    final timelineClip = find.ancestor(
      of: find.byType(DalmProgressIndicator),
      matching: find.byWidgetPredicate(
        (widget) => widget is ClipRect && widget.clipper != null,
      ),
    );
    final trackSize = tester.getSize(timelineClip);
    double revealedWidth() =>
        tester.widget<ClipRect>(timelineClip).clipper!.getClip(trackSize).width;

    final start = revealedWidth();
    expect(start, 14);
    await tester.pump(const Duration(milliseconds: 120));
    expect(
      revealedWidth(),
      allOf(greaterThan(start), lessThan(trackSize.width)),
    );
    await tester.pumpAndSettle();
    expect(revealedWidth(), trackSize.width);

    expect(find.text('오늘의 기록'), findsOneWidget);
    expect(find.text('오늘의 장면을 남겼어요.'), findsOneWidget);
    expect(find.text('평행한 순간 탐색 시작'), findsOneWidget);
    expect(find.text('1일째 / 7일'), findsOneWidget);
    expect(find.text('오늘 화면으로 돌아가기'), findsOneWidget);
    expect(find.text('내 순간 자세히 보기'), findsOneWidget);
    // 보조 행동은 테두리 버튼이 아니라 글씨만 보인다.
    expect(find.widgetWithText(DalmTextAction, '내 순간 자세히 보기'), findsOneWidget);
    expect(find.widgetWithText(DalmButton, '내 순간 자세히 보기'), findsNothing);

    final imageSize = tester.getSize(find.byKey(const Key('photoRecordImage')));
    expect(imageSize, const Size(200, 250));
    expect(tester.takeException(), isNull);
  });

  testWidgets('동작 줄이기가 켜져 있으면 탐색 타임라인을 바로 보여준다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: PhotoRecordScreen(
          imagePath: imageFile.path,
          photoId: 'test-photo-id',
          deleteImageOnDispose: false,
        ),
      ),
    );

    expect(find.text('1일째 / 7일'), findsOneWidget);
    expect(find.byType(DalmProgressIndicator), findsOneWidget);
    expect(
      find.ancestor(
        of: find.byType(DalmProgressIndicator),
        matching: find.byType(TweenAnimationBuilder<double>),
      ),
      findsNothing,
    );
  });
}
