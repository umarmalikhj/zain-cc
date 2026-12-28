import 'app_failure.dart';

/// Return type of repository operations. Repositories do not throw for
/// expected failures; callers must handle both cases.
sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);

  final AppFailure failure;
}

/// Runs [action] and converts a thrown [Exception] into an [Err].
///
/// Programming errors ([Error]) are deliberately not caught.
Future<Result<T>> guard<T>(
  Future<T> Function() action, {
  required AppFailure Function(Exception cause) onException,
}) async {
  try {
    return Ok(await action());
  } on Exception catch (cause) {
    return Err(onException(cause));
  }
}
