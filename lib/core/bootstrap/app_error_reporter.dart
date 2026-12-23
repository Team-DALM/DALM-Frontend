import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// 앱에서 아무도 처리하지 않은 오류가 모이는 곳.
///
/// 지금은 개발자 로그에만 남긴다. 오류 수집 도구를 붙이려면 개인정보
/// 처리방침부터 정해야 하므로, 정해지면 여기 한 곳에만 붙인다.
void reportAppError(Object error, StackTrace? stackTrace, {String? context}) {
  developer.log(
    context ?? '처리되지 않은 오류',
    name: 'dalm.error',
    level: 1000,
    error: error,
    stackTrace: stackTrace,
  );
}

/// 화면을 그리다 난 오류와 그 밖의 비동기 오류를 [reportAppError]로 보낸다.
///
/// 원래 하던 콘솔 출력은 그대로 이어서 하게 둔다.
void installAppErrorHandlers() {
  final previousFlutterHandler = FlutterError.onError;
  FlutterError.onError = (details) {
    previousFlutterHandler?.call(details);
    reportAppError(
      details.exception,
      details.stack,
      context: details.context?.toDescription(),
    );
  };

  final dispatcher = PlatformDispatcher.instance;
  final previousPlatformHandler = dispatcher.onError;
  dispatcher.onError = (error, stackTrace) {
    reportAppError(error, stackTrace);
    // 처리했다고 답하면 엔진이 콘솔에 남기지 않으므로 앞선 처리에 맡긴다.
    return previousPlatformHandler?.call(error, stackTrace) ?? false;
  };
}
