import 'package:material_ui/material_ui.dart';

import '../../../app/theme/spacing.dart';
import '../domain/catalogue.dart';

class CategoryTile extends StatelessWidget {
  const CategoryTile({required this.category, required this.onTap, super.key});

  final CatalogueCategory category;
  final VoidCallback onTap;

  /// Stand-in icons until the catalogue supplies category images.
  static const _icons = {
    'demo-wires': Icons.cable,
    'demo-switches': Icons.power,
    'demo-lighting': Icons.lightbulb_outline,
    'demo-fans': Icons.mode_fan_off_outlined,
    'demo-protection': Icons.electrical_services,
    'demo-conduits': Icons.plumbing,
    'demo-appliances': Icons.water_drop_outlined,
    'demo-tools': Icons.handyman_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radius),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(AppSpacing.radius),
              ),
              child: Icon(
                _icons[category.id] ?? Icons.category_outlined,
                size: 32,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            category.name,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelMedium,
          ),
        ],
      ),
    );
  }
}
