import '../../../core/errors/result.dart';

enum ThemePreference { system, light, dark }

abstract interface class ThemePreferenceRepository {
  Future<Result<ThemePreference>> load();

  Future<Result<void>> save(ThemePreference preference);
}
