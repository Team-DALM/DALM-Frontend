import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/bootstrap/bootstrap.dart';
import 'core/network/retry_policy.dart';

Future<void> main() async {
  await bootstrap(
    app: const ProviderScope(retry: dalmRetry, child: DalmApp()),
  );
}
