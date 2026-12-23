import 'package:dalm/core/config/app_config.dart';
import 'package:dalm/features/profile/presentation/views/profile_app_info_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const launcher = MethodChannel('plugins.flutter.io/url_launcher');

  /// 메일 앱이 있는지([hasMailApp])에 맞춰 열린 주소와 복사한 글을 모은다.
  ({List<String> opened, List<String> copied}) mockPhone(
    WidgetTester tester, {
    required bool hasMailApp,
  }) {
    final opened = <String>[];
    final copied = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(launcher, (call) async {
      if (!hasMailApp) throw PlatformException(code: 'ACTIVITY_NOT_FOUND');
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
    return (opened: opened, copied: copied);
  }

  Future<void> openScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileAppVersionProvider.overrideWith((ref) async => '1.2.0'),
        ],
        child: const MaterialApp(home: ProfileAppInfoScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('문의하기를 누르면 메일 앱을 연다', (tester) async {
    final phone = mockPhone(tester, hasMailApp: true);
    await openScreen(tester);
    expect(find.text(AppConfig.supportEmail), findsOneWidget);

    await tester.tap(find.text('문의하기'));
    await tester.pumpAndSettle();

    final mail = Uri.parse(phone.opened.single);
    expect(mail.scheme, 'mailto');
    expect(mail.path, AppConfig.supportEmail);
    // 빈칸이 '+'로 바뀌면 메일 제목에 그대로 보인다.
    expect(mail.query, isNot(contains('+')));
    expect(Uri.decodeComponent(mail.query), 'subject=[DALM 문의]');
    expect(phone.copied, isEmpty);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('메일 앱이 없으면 주소를 복사하고 알려 준다', (tester) async {
    final phone = mockPhone(tester, hasMailApp: false);
    await openScreen(tester);

    await tester.tap(find.text('문의하기'));
    await tester.pumpAndSettle();

    expect(phone.copied, [AppConfig.supportEmail]);
    expect(find.text('이메일 앱을 열 수 없어 문의 주소를 복사했어요.'), findsOneWidget);
  });
}
