import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zain_electricals/app/app.dart';
import 'package:zain_electricals/app/theme/app_theme.dart';
import 'package:zain_electricals/app/theme/brand_colors.dart';
import 'package:zain_electricals/core/database/app_database.dart';
import 'package:zain_electricals/core/errors/result.dart';
import 'package:zain_electricals/features/settings/domain/theme_preference.dart';
import 'package:zain_electricals/features/settings/presentation/theme_controller.dart';
import 'package:zain_electricals/shared/widgets/brand_logo.dart';

class _MemoryThemeRepository implements ThemePreferenceRepository {
  ThemePreference saved = ThemePreference.light;

  @override
  Future<Result<ThemePreference>> load() async => Ok(saved);

  @override
  Future<Result<void>> save(ThemePreference preference) async {
    saved = preference;
    return const Ok(null);
  }
}

void main() {
  late _MemoryThemeRepository themes;

  setUp(() => themes = _MemoryThemeRepository());

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          themePreferenceRepositoryProvider.overrideWithValue(themes),
          databaseReadyProvider.overrideWith((ref) async {}),
        ],
        child: const ZainApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('launches on the home screen', (tester) async {
    await pumpApp(tester);

    expect(find.byType(BrandLogo), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('bottom navigation reaches each screen', (tester) async {
    await pumpApp(tester);

    for (final (label, content) in const [
      ('Products', 'The product catalogue is not built yet.'),
      ('Quotes', 'Quotations are not built yet.'),
      ('More', 'Local database'),
      ('Home', 'No categories yet'),
    ]) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(label),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(content), findsOneWidget);
    }
  });

  testWidgets('choosing dark changes the theme and saves it', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(NavigationBar));
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(themes.saved, ThemePreference.dark);
  });

  test('themes use the approved brand colours', () {
    expect(AppTheme.light.colorScheme.primary, BrandColors.blue);
    expect(AppTheme.light.scaffoldBackgroundColor, BrandColors.nearWhite);
    expect(AppTheme.dark.colorScheme.primary, BrandColors.blueOnDark);
  });
}
