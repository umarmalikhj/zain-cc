import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zain_electricals/core/database/app_database.dart';
import 'package:zain_electricals/core/errors/result.dart';
import 'package:zain_electricals/features/settings/data/drift_theme_preference_repository.dart';
import 'package:zain_electricals/features/settings/domain/theme_preference.dart';

void main() {
  late AppDatabase database;
  late DriftThemePreferenceRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftThemePreferenceRepository(database);
  });

  tearDown(() => database.close());

  Future<ThemePreference> load() async =>
      (await repository.load() as Ok<ThemePreference>).value;

  test('opens and answers a query', () async {
    await expectLater(database.verify(), completes);
  });

  test('theme defaults to the system setting', () async {
    expect(await load(), ThemePreference.system);
  });

  test('saving again replaces the single row', () async {
    await repository.save(ThemePreference.dark);
    await repository.save(ThemePreference.light);

    expect(await load(), ThemePreference.light);
    expect(await database.select(database.localState).get(), hasLength(1));
  });
}
