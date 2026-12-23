import 'dart:async';
import 'dart:convert';

import 'package:dalm/core/bootstrap/app_error_reporter.dart';
import 'package:dalm/core/bootstrap/bootstrap.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('카카오와 Firebase를 시작하지 못해도 앱은 뜬다', (tester) async {
    // 테스트에는 두 SDK의 기기 쪽 구현이 없고 카카오 키도 비어 있어 둘 다 실패한다.
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMessageHandler('flutter/assets', (message) async {
      final key = utf8.decode(Uint8List.sublistView(message!));
      if (key != '.env') return null;
      return ByteData.sublistView(
        utf8.encode('API_BASE_URL=https://example.com/v1/'),
      );
    });
    SharedPreferences.setMockInitialValues({});
    final originalFlutter = FlutterError.onError;
    final originalPlatform = PlatformDispatcher.instance.onError;

    await tester.runAsync(
      () => bootstrap(app: const Text('APP', textDirection: TextDirection.ltr)),
    );
    FlutterError.onError = originalFlutter;
    PlatformDispatcher.instance.onError = originalPlatform;
    messenger.setMockMessageHandler('flutter/assets', null);
    await tester.pump();

    expect(find.text('APP'), findsOneWidget);
  });

  test('준비 하나가 실패해도 다음으로 넘어간다', () async {
    var next = false;

    await runStartupStep('동기 오류', () => throw StateError('실패'));
    await runStartupStep('비동기 오류', () async => throw Exception('실패'));
    await runStartupStep('다음 준비', () async => next = true);

    expect(next, isTrue);
  });

  test('준비가 끝나지 않으면 정해진 시간까지만 기다린다', () async {
    final stopwatch = Stopwatch()..start();

    await runStartupStep(
      '멈춘 준비',
      () => Completer<void>().future,
      timeout: const Duration(milliseconds: 20),
    );

    expect(stopwatch.elapsed, lessThan(const Duration(seconds: 2)));
  });

  test('처리되지 않은 오류를 받으면서 원래 하던 콘솔 출력도 그대로 둔다', () {
    final dispatcher = PlatformDispatcher.instance;
    final originalFlutter = FlutterError.onError;
    final originalPlatform = dispatcher.onError;
    addTearDown(() {
      FlutterError.onError = originalFlutter;
      dispatcher.onError = originalPlatform;
    });
    final flutterErrors = <Object>[];
    final platformErrors = <Object>[];
    FlutterError.onError = (details) => flutterErrors.add(details.exception);
    dispatcher.onError = (error, _) {
      platformErrors.add(error);
      return true;
    };

    installAppErrorHandlers();
    FlutterError.onError!(const FlutterErrorDetails(exception: 'build'));
    final handled = dispatcher.onError!('async', StackTrace.empty);

    expect(flutterErrors, ['build']);
    expect(platformErrors, ['async']);
    expect(handled, isTrue);

    // 앞선 처리가 없으면 처리하지 않았다고 답해 엔진이 콘솔에 남기게 한다.
    dispatcher.onError = null;
    installAppErrorHandlers();
    expect(dispatcher.onError!('async', StackTrace.empty), isFalse);
  });
}
