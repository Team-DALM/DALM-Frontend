import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../storage/token_storage_provider.dart';
import 'auth/session_end.dart';
import 'auth/token_refresher.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/language_interceptor.dart';

BaseOptions _createBaseOptions() {
  return BaseOptions(
    baseUrl: AppConfig.apiBaseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 15),
    sendTimeout: const Duration(seconds: 30),
    headers: const {
      Headers.acceptHeader: Headers.jsonContentType,
      Headers.contentTypeHeader: Headers.jsonContentType,
    },
  );
}

final refreshDioProvider = Provider<Dio>((ref) {
  ref.watch(accountSessionProvider);
  final dio = Dio(_createBaseOptions())
    ..interceptors.add(LanguageInterceptor());

  ref.onDispose(() => dio.close(force: true));

  return dio;
});

final tokenRefresherProvider = Provider<TokenRefresher>((ref) {
  final refreshDio = ref.watch(refreshDioProvider);
  final tokenStorage = ref.watch(tokenStorageProvider);

  final refresher = TokenRefresher(dio: refreshDio, tokenStorage: tokenStorage);
  TokenRefresher.current = refresher;
  ref.onDispose(() {
    if (identical(TokenRefresher.current, refresher)) {
      TokenRefresher.current = null;
    }
  });
  return refresher;
});

final dioProvider = Provider<Dio>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);
  final tokenRefresher = ref.watch(tokenRefresherProvider);
  final session = ref.watch(accountSessionProvider);

  final dio = Dio(_createBaseOptions());

  dio.interceptors.add(LanguageInterceptor());
  dio.interceptors.add(
    AuthInterceptor(
      dio: dio,
      tokenStorage: tokenStorage,
      tokenRefresher: tokenRefresher,
      onSessionEnded: (reason) {
        // 이미 끝난 로그인의 늦은 응답이 새 로그인을 끝내지 않게 한다.
        if (!ref.mounted || ref.read(accountSessionProvider) != session) return;
        ref.read(sessionEndProvider.notifier).report(reason);
      },
    ),
  );

  ref.onDispose(() => dio.close(force: true));

  return dio;
});
