import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zain_electricals/app/app.dart';
import 'package:zain_electricals/core/database/app_database.dart';
import 'package:zain_electricals/core/errors/result.dart';
import 'package:zain_electricals/features/catalogue/presentation/catalogue_providers.dart';
import 'package:zain_electricals/features/settings/domain/theme_preference.dart';
import 'package:zain_electricals/features/settings/presentation/theme_controller.dart';
import 'package:zain_electricals/shared/widgets/brand_logo.dart';

class _Theme implements ThemePreferenceRepository {
  _Theme(this.preference);

  final ThemePreference preference;

  @override
  Future<Result<ThemePreference>> load() async => Ok(preference);

  @override
  Future<Result<void>> save(ThemePreference preference) async => const Ok(null);
}

Future<void> _loadFonts() async {
  final dir =
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  Future<ByteData> read(String name) async =>
      ByteData.sublistView(await File('$dir/$name').readAsBytes());

  final roboto = FontLoader('Roboto')
    ..addFont(read('Roboto-Regular.ttf'))
    ..addFont(read('Roboto-Medium.ttf'))
    ..addFont(read('Roboto-Bold.ttf'));
  final icons = FontLoader('MaterialIcons')
    ..addFont(read('MaterialIcons-Regular.otf'));
  await roboto.load();
  await icons.load();
}

void main() {
  setUpAll(_loadFonts);

  void shot(
    String name, {
    Size size = const Size(360, 800),
    double textScale = 1,
    String query = '',
    bool demo = true,
    ThemePreference theme = ThemePreference.light,
  }) {
    testWidgets(name, (tester) async {
      debugDisableShadows = false;
      tester.view
        ..physicalSize = size * 2
        ..devicePixelRatio = 2;
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            themePreferenceRepositoryProvider.overrideWithValue(_Theme(theme)),
            databaseReadyProvider.overrideWith((ref) async {}),
            demoDataEnabledProvider.overrideWithValue(demo),
          ],
          child: const ZainApp(),
        ),
      );
      await tester.runAsync(
        () => precacheImage(
          const AssetImage(BrandLogo.asset),
          tester.element(find.byType(ZainApp)),
        ),
      );
      await tester.pumpAndSettle();
      if (query.isNotEmpty) {
        await tester.enterText(find.byType(TextField), query);
        await tester.pumpAndSettle();
      }

      await expectLater(
        find.byType(ZainApp),
        matchesGoldenFile('../docs/screenshots/$name.png'),
      );
      debugDisableShadows = true;
    });
  }

  shot('home_light');
  shot('home_dark', theme: ThemePreference.dark);
  shot('search_results', query: 'wire');
  shot('home_empty', demo: false);
  shot('small_large_text', size: const Size(320, 640), textScale: 1.5);
}
