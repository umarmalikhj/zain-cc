import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Which set of resources the app is built against.
///
/// Chosen at build time with `--dart-define=APP_ENV=<name>`.
enum AppEnvironment {
  development('development', 'zain_development'),
  testing('testing', 'zain_testing'),
  production('production', 'zain');

  const AppEnvironment(this.label, this.databaseName);

  final String label;

  /// Separate files keep trial data out of the production database.
  final String databaseName;

  static AppEnvironment current() => parse(
    const String.fromEnvironment('APP_ENV', defaultValue: 'development'),
  );

  /// Rejects unknown names so that a typing mistake cannot pick a default.
  static AppEnvironment parse(String value) => values.firstWhere(
    (environment) => environment.label == value,
    orElse: () => throw ArgumentError.value(value, 'APP_ENV'),
  );
}

final appEnvironmentProvider = Provider<AppEnvironment>(
  (ref) => AppEnvironment.development,
);
