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
