import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/bootstrap/bootstrap.dart';

Future<void> main() async {
  await bootstrap(app: const ProviderScope(child: DalmApp()));
}
