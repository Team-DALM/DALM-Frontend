import 'package:dalm/core/config/app_config.dart';
import 'package:dalm/features/safety/presentation/widgets/report_inquiry_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const launcher = MethodChannel('plugins.flutter.io/url_launcher');

  for (final hasMailApp in [true, false]) {
    testWidgets(hasMailApp ? '신고 번호를 담아 메일 앱을 연다' : '메일 앱이 없으면 문의 주소를 복사한다', (
      tester,
    ) async {
      final opened = <String>[];
      final copied = <String>[];
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(launcher, (call) async {
        if (!hasMailApp) return false;
        opened.add((call.arguments as Map)['url'] as String);
        return true;
      });
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(launcher, null);
        messenger.setMockMethodCallHandler(SystemChannels.platform, null);
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () =>
                    showReportInquiryDialog(context, reportId: '신고 R-12'),
                child: const Text('열기'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('열기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('이메일 앱 열기'));
      await tester.pumpAndSettle();

      expect(find.byType(ReportInquiryDialog), findsNothing);
      if (hasMailApp) {
        // 빈칸이 '+'로 바뀌면 메일 제목과 본문에 그대로 보인다.
        expect(opened.single, isNot(contains('+')));
        final query = Uri.decodeComponent(Uri.parse(opened.single).query);
        expect(query, contains('subject=[DALM 문의] 신고 내역 관련 문의'));
        expect(query, contains('신고 번호: 신고 R-12'));
        expect(copied, isEmpty);
      } else {
        expect(copied, [AppConfig.supportEmail]);
        expect(find.text('이메일 앱을 열 수 없어 문의 주소를 복사했어요.'), findsOneWidget);
      }
    });
  }
}
