import 'package:material_ui/material_ui.dart';

import '../../../app/theme/spacing.dart';
import '../domain/catalogue.dart';
import 'category_tile.dart';

/// Fits as many columns as the width and text size allow. Rows take the height
/// of their labels, so long names wrap without being cut off.
class CategoryGrid extends StatelessWidget {
  const CategoryGrid({
    required this.categories,
    required this.onSelected,
    super.key,
  });

  static const _minimumTileWidth = 76.0;

  final List<CatalogueCategory> categories;
  final ValueChanged<CatalogueCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(12) / 12;
    final minimum = _minimumTileWidth * textScale.clamp(1.0, 2.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns =
            ((constraints.maxWidth + AppSpacing.sm) /
                    (minimum + AppSpacing.sm))
                .floor()
                .clamp(2, 6);
        // Rounded down so that rounding errors cannot push a tile to a new row.
        final width =
            ((constraints.maxWidth - AppSpacing.sm * (columns - 1)) / columns)
                .floorToDouble();

        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.lg,
          children: [
            for (final category in categories)
              SizedBox(
                width: width,
                child: CategoryTile(
                  category: category,
                  onTap: () => onSelected(category),
                ),
              ),
          ],
        );
      },
    );
  }
}
