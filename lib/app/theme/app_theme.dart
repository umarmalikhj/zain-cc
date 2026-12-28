import 'package:material_ui/material_ui.dart';

import 'brand_colors.dart';

abstract final class AppTheme {
  static final light = _build(
    ColorScheme.fromSeed(seedColor: BrandColors.blue).copyWith(
      // Set explicitly: a seed alone would shift the brand blue.
      primary: BrandColors.blue,
      onPrimary: BrandColors.nearWhite,
      surface: BrandColors.nearWhite,
    ),
  );

  static final dark = _build(
    ColorScheme.fromSeed(
      seedColor: BrandColors.blue,
      brightness: Brightness.dark,
    ).copyWith(
      primary: BrandColors.blueOnDark,
      onPrimary: BrandColors.onBlueOnDark,
      surface: BrandColors.darkBackground,
    ),
  );

  static ThemeData _build(ColorScheme scheme) => ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );
}
