import 'package:material_ui/material_ui.dart';

import '../../features/catalogue/domain/catalogue.dart';

/// Status colours. Always shown together with an icon and words.
abstract final class StockColors {
  static Color of(BuildContext context, StockStatus status) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;

    return switch (status) {
      StockStatus.inStock =>
        dark ? const Color(0xFF7BDA9A) : const Color(0xFF1B6E3C),
      StockStatus.lowStock =>
        dark ? const Color(0xFFFFB95C) : const Color(0xFF8A5300),
      StockStatus.outOfStock => theme.colorScheme.error,
    };
  }
}
