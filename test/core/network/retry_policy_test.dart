import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/core/network/retry_policy.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  NetworkException failure(NetworkExceptionType type, [int? statusCode]) =>
      NetworkException(type: type, message: '', statusCode: statusCode);

  test('끊긴 연결과 5xx는 두 번까지만, 합쳐서 1초 안에 다시 시도한다', () {
    for (final error in [
      failure(NetworkExceptionType.connection),
      failure(NetworkExceptionType.unknown),
      failure(NetworkExceptionType.badResponse, 503),
      DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.connectionError,
      ),
    ]) {
      final delays = [for (var i = 0; i < 3; i++) dalmRetry(i, error)];
      expect(delays.last, isNull, reason: '$error');
      final total = delays.nonNulls.fold(Duration.zero, (a, b) => a + b);
      expect(delays.nonNulls, hasLength(2));
      expect(total, lessThan(const Duration(seconds: 1)));
    }
  });

  test('4xx와 이미 오래 기다린 시간 초과, 그 밖의 오류는 다시 시도하지 않는다', () {
    for (final error in [
      failure(NetworkExceptionType.badResponse, 401),
      failure(NetworkExceptionType.badResponse, 404),
      failure(NetworkExceptionType.badResponse, 422),
      failure(NetworkExceptionType.badResponse, 429),
      failure(NetworkExceptionType.connectionTimeout),
      failure(NetworkExceptionType.receiveTimeout),
      failure(NetworkExceptionType.cancelled),
      const FormatException('응답 형식'),
      StateError('프로그램 오류'),
    ]) {
      expect(dalmRetry(0, error), isNull, reason: '$error');
    }
  });

  testWidgets('연결이 끊긴 화면은 2초 안에 로딩에서 오류로 넘어간다', (tester) async {
    var requests = 0;
    final container = ProviderContainer.test(retry: dalmRetry);
    final provider = FutureProvider<int>((ref) async {
      requests++;
      throw failure(NetworkExceptionType.connection);
    });
    container.listen(provider, (_, _) {});
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    final state = container.read(provider);
    expect(state.isLoading, isFalse);
    expect(state.hasError, isTrue);
    expect(requests, 3);
  });
}
