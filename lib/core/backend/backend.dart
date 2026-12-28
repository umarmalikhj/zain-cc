import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../errors/app_failure.dart';
import '../errors/result.dart';

/// Boundary to the hosted backend (Firebase).
///
/// Feature code depends on this and on repository interfaces, never on a
/// Firebase SDK directly.
abstract interface class Backend {
  bool get isConfigured;

  Future<Result<void>> initialise();
}

/// Used until Firebase projects exist. It connects to nothing and says so.
final class UnconfiguredBackend implements Backend {
  const UnconfiguredBackend();

  @override
  bool get isConfigured => false;

  @override
  Future<Result<void>> initialise() async =>
      const Err(NotConfiguredFailure('The backend is not set up yet.'));
}

final backendProvider = Provider<Backend>(
  (ref) => const UnconfiguredBackend(),
);
