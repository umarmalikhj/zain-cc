import 'package:material_ui/material_ui.dart';

import '../../../app/theme/spacing.dart';
import '../../../app/theme/stock_colors.dart';
import '../../../core/money/format_rupees.dart';
import '../../../core/quantity/quantity.dart';
import '../domain/catalogue.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    required this.product,
    required this.showQuantity,
    this.isDemo = false,
    super.key,
  });

  final Product product;

  /// Whether the viewer is permitted to see the exact stock quantity.
  final bool showQuantity;
  final bool isDemo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (label, icon) = switch (product.stockStatus) {
      StockStatus.inStock => ('In stock', Icons.check_circle_outline),
      StockStatus.lowStock => ('Low stock', Icons.error_outline),
      StockStatus.outOfStock => ('Out of stock', Icons.cancel_outlined),
    };
    final color = StockColors.of(context, product.stockStatus);
    final quantity = product.stockQuantity;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isDemo)
              Text(
                'DEMO',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            Text(product.name, style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.xs,
              children: [
                Text(
                  '${formatRupees(product.price)} / ${product.unit}',
                  style: theme.textTheme.titleMedium,
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 18, color: color),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        label,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (showQuantity && quantity != null)
              Text(
                'Quantity: ${_format(quantity)} ${product.unit}',
                style: theme.textTheme.bodySmall,
              ),
          ],
        ),
      ),
    );
  }

  static String _format(Quantity quantity) {
    final whole = quantity.thousandths ~/ 1000;
    final part = (quantity.thousandths % 1000).toString().padLeft(3, '0');
    final trimmed = part.replaceFirst(RegExp(r'0+$'), '');
    return trimmed.isEmpty ? '$whole' : '$whole.$trimmed';
  }
}
