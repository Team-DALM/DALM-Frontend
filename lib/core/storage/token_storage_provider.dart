import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'secure_token_storage.dart';
import 'token_storage.dart';

final flutterSecureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  final secureStorage = ref.watch(flutterSecureStorageProvider);

  return SecureTokenStorage(secureStorage);
});

/// A new account session disposes network clients and their dependent caches.
final accountSessionProvider = NotifierProvider<AccountSession, int>(
  AccountSession.new,
);

final class AccountSession extends Notifier<int> {
  @override
  int build() => 0;

  void reset() => state++;
}

/// autoDispose provider가 받은 값을 지금 계정을 쓰는 동안만 들고 있게 한다.
/// 계정이 바뀌면 앞 계정의 값까지 함께 버려진다.
///
/// 받기 전부터 잡아 둔다. 다시 받는 중이거나 실패했을 때 화면에서 잠깐 벗어나도
/// 보던 값이 사라지지 않는다.
Future<T> keepForAccount<T>(Ref ref, Future<T> Function() load) {
  ref
    ..watch(accountSessionProvider)
    ..keepAlive();
  return load();
}
