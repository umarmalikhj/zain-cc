import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/errors/result.dart';
import '../domain/theme_preference.dart';

final class DriftThemePreferenceRepository
    implements ThemePreferenceRepository {
  const DriftThemePreferenceRepository(this._database);

  final AppDatabase _database;

  @override
  Future<Result<ThemePreference>> load() => guard(
    () async {
      final row = await _database
          .select(_database.localState)
          .getSingleOrNull();
      return ThemePreference.values.asNameMap()[row?.theme] ??
          ThemePreference.system;
    },
    onException: (cause) =>
        StorageFailure('Could not read the theme setting.', cause: cause),
  );

  @override
  Future<Result<void>> save(ThemePreference preference) => guard(
    () async {
      await _database
          .into(_database.localState)
          .insertOnConflictUpdate(
            LocalStateCompanion.insert(
              id: const Value(0),
              theme: Value(preference.name),
            ),
          );
    },
    onException: (cause) =>
        StorageFailure('Could not save the theme setting.', cause: cause),
  );
}
