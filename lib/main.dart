import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/environment/app_environment.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(buildRoot(AppEnvironment.current()));
}

/// Wraps [app] in the provider scope for [environment].
Widget buildRoot(AppEnvironment environment, {Widget app = const ZainApp()}) {
  return ProviderScope(
    overrides: [appEnvironmentProvider.overrideWithValue(environment)],
    // Local failures are shown to the user, not retried silently.
    retry: (retryCount, error) => null,
    child: app,
  );
}
