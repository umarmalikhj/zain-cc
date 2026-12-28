/// Failures the app expects and can explain to a user.
///
/// [message] is safe to show. [cause] is for diagnostics only.
sealed class AppFailure {
  const AppFailure(this.message, {this.cause});

  final String message;
  final Object? cause;
}

final class StorageFailure extends AppFailure {
  const StorageFailure(super.message, {super.cause});
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure(super.message, {super.cause});
}

final class PermissionFailure extends AppFailure {
  const PermissionFailure(super.message, {super.cause});
}

final class ValidationFailure extends AppFailure {
  const ValidationFailure(super.message, {super.cause});
}

final class NotConfiguredFailure extends AppFailure {
  const NotConfiguredFailure(super.message, {super.cause});
}
