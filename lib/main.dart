import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/environment/app_environment.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final environment = AppEnvironment.current();

  runApp(
    ProviderScope(
      overrides: [appEnvironmentProvider.overrideWithValue(environment)],
      // Local failures are shown to the user, not retried silently.
      retry: (retryCount, error) => null,
      child: const ZainApp(),
    ),
  );
}
