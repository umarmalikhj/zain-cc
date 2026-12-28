import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/errors/result.dart';
import '../data/drift_theme_preference_repository.dart';
import '../domain/theme_preference.dart';

final themePreferenceRepositoryProvider = Provider<ThemePreferenceRepository>(
  (ref) => DriftThemePreferenceRepository(ref.watch(appDatabaseProvider)),
);

final themeControllerProvider =
    AsyncNotifierProvider<ThemeController, ThemePreference>(
      ThemeController.new,
    );

class ThemeController extends AsyncNotifier<ThemePreference> {
  @override
  Future<ThemePreference> build() async {
    final result = await ref.watch(themePreferenceRepositoryProvider).load();
    return switch (result) {
      Ok(:final value) => value,
      Err() => ThemePreference.system,
    };
  }

  /// Applies [preference] at once and reports whether it was also saved.
  Future<Result<void>> select(ThemePreference preference) async {
    await future;
    state = AsyncData(preference);
    return ref.read(themePreferenceRepositoryProvider).save(preference);
  }
}
