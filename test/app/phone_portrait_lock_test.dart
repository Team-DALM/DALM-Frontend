import 'dart:io';

import 'package:dalm/app/phone_portrait_lock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<List<Object?>> requests;

  Future<void> pumpAt(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    await tester.pumpWidget(
      const MaterialApp(home: SizedBox.shrink(), builder: _lock),
    );
    await tester.pump();
  }

  void record(WidgetTester tester) {
    requests = [];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemChrome.setPreferredOrientations') {
          requests.add(call.arguments as List<Object?>);
        }
        return null;
      },
    );
    addTearDown(() {
      tester.view.reset();
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      );
    });
  }

  testWidgets('안드로이드 폰은 세로로만 쓴다', (tester) async {
    record(tester);
    await pumpAt(tester, const Size(411, 891));
    // 화면이 다시 그려져도 같은 요청을 되풀이하지 않는다.
    await pumpAt(tester, const Size(411, 860));

    expect(requests, [
      ['DeviceOrientation.portraitUp'],
    ]);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('안드로이드 태블릿과 펼친 폴더블은 돌릴 수 있다', (tester) async {
    record(tester);
    await pumpAt(tester, const Size(1280, 800));
    expect(requests, [isEmpty]);

    // 접으면 폰처럼 세로로 고정하고, 펼치면 다시 푼다.
    await pumpAt(tester, const Size(411, 891));
    await pumpAt(tester, const Size(800, 1280));
    expect(requests.skip(1), [
      ['DeviceOrientation.portraitUp'],
      isEmpty,
    ]);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('아이폰과 아이패드는 Info.plist에 맡긴다', (tester) async {
    record(tester);
    await pumpAt(tester, const Size(390, 844));
    expect(requests, isEmpty);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  test('Info.plist는 아이폰만 세로로 고정하고 아이패드는 네 방향을 둔다', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    List<String> orientations(String key) {
      final array = RegExp(
        '<key>${RegExp.escape(key)}</key>\\s*<array>(.*?)</array>',
        dotAll: true,
      ).firstMatch(plist)!.group(1)!;
      return [
        for (final match in RegExp(
          'UIInterfaceOrientation(\\w+)',
        ).allMatches(array))
          match.group(1)!,
      ];
    }

    expect(orientations('UISupportedInterfaceOrientations'), ['Portrait']);
    expect(orientations('UISupportedInterfaceOrientations~ipad'), hasLength(4));
  });
}

Widget _lock(BuildContext context, Widget? child) =>
    PhonePortraitLock(child: child!);
