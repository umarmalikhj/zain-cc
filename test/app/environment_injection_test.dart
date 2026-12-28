import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zain_electricals/core/environment/app_environment.dart';
import 'package:zain_electricals/main.dart';

/// Literal names, so that renaming a database file fails this test.
const _databaseNames = {
  'development': 'zain_development',
  'testing': 'zain_testing',
  'production': 'zain',
};

/// CI also runs this file with other values of APP_ENV.
const _selected = String.fromEnvironment(
  'APP_ENV',
  defaultValue: 'development',
);

void main() {
  // A blank child stands in for the app, so that no database is opened.
  Future<AppEnvironment> provided(
    WidgetTester tester,
    AppEnvironment environment,
  ) async {
    await tester.pumpWidget(
      buildRoot(environment, app: const SizedBox.shrink()),
    );
    final element = tester.element(find.byType(SizedBox));
    return ProviderScope.containerOf(element).read(appEnvironmentProvider);
  }

  testWidgets('build-time APP_ENV reaches the provider', (tester) async {
    final environment = await provided(tester, AppEnvironment.current());

    expect(environment.label, _selected);
    expect(environment.databaseName, _databaseNames[_selected]);
  });

  for (final name in _databaseNames.keys) {
    testWidgets('$name selects its database', (tester) async {
      final environment = await provided(tester, AppEnvironment.parse(name));

      expect(environment.label, name);
      expect(environment.databaseName, _databaseNames[name]);
    });
  }
}
