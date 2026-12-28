import 'package:flutter_test/flutter_test.dart';
import 'package:zain_electricals/core/backend/backend.dart';
import 'package:zain_electricals/core/environment/app_environment.dart';
import 'package:zain_electricals/core/errors/app_failure.dart';
import 'package:zain_electricals/core/errors/result.dart';

void main() {
  test('every environment parses and has its own database', () {
    for (final environment in AppEnvironment.values) {
      expect(AppEnvironment.parse(environment.label), environment);
    }
    expect(
      AppEnvironment.values.map((e) => e.databaseName).toSet(),
      hasLength(AppEnvironment.values.length),
    );
  });

  test('an unknown environment name is rejected', () {
    expect(() => AppEnvironment.parse('prod'), throwsArgumentError);
  });

  test('guard returns the value or the mapped failure', () async {
    AppFailure map(Exception cause) => StorageFailure('failed', cause: cause);

    final ok = await guard(() async => 1, onException: map);
    final err = await guard<int>(
      () async => throw const FormatException(),
      onException: map,
    );

    expect(ok, isA<Ok<int>>().having((r) => r.value, 'value', 1));
    expect(
      err,
      isA<Err<int>>().having(
        (r) => r.failure,
        'failure',
        isA<StorageFailure>(),
      ),
    );
  });

  test('the unconfigured backend does not pretend to work', () async {
    const backend = UnconfiguredBackend();

    expect(backend.isConfigured, isFalse);
    expect(await backend.initialise(), isA<Err<void>>());
  });
}
