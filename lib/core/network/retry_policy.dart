import 'package:dio/dio.dart';

import '../error/network_exception.dart';

/// 앱 전체에서 쓰는 Riverpod 자동 재시도 규칙.
///
/// Riverpod 기본값은 모든 예외를 10번, 약 38초 동안 다시 시도해서 그동안 화면이
/// 로딩에 머문다. 잠깐 끊긴 연결과 서버 오류(5xx)만 두 번 빠르게 다시 시도하고,
/// 다시 해도 같은 답이 올 요청 오류(4xx)는 바로 오류 화면으로 넘긴다.
Duration? dalmRetry(int retryCount, Object error) {
  if (retryCount >= 2 || !_mayRecover(error)) return null;
  return Duration(milliseconds: 300 * (retryCount + 1));
}

bool _mayRecover(Object error) {
  final failure = error is DioException
      ? NetworkException.fromDioException(error)
      : error;
  if (failure is! NetworkException) return false;
  return switch (failure.type) {
    NetworkExceptionType.connection || NetworkExceptionType.unknown => true,
    NetworkExceptionType.badResponse => (failure.statusCode ?? 0) >= 500,
    // 제한 시간까지 이미 10초 넘게 기다렸으므로 더 기다리게 하지 않는다.
    NetworkExceptionType.connectionTimeout ||
    NetworkExceptionType.sendTimeout ||
    NetworkExceptionType.receiveTimeout ||
    NetworkExceptionType.transformTimeout ||
    NetworkExceptionType.badCertificate ||
    NetworkExceptionType.cancelled => false,
  };
}
