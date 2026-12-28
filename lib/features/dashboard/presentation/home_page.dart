import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/spacing.dart';
import '../../../core/errors/result.dart';
import '../../../core/permissions/permissions.dart';
import '../../../shared/widgets/app_search_bar.dart';
import '../../../shared/widgets/brand_logo.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_strip.dart';
import '../../catalogue/presentation/catalogue_providers.dart';
import '../../catalogue/presentation/category_grid.dart';
import '../../catalogue/presentation/product_card.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({required this.onOpenProducts, super.key});

  final VoidCallback onOpenProducts;

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _search = TextEditingController();
  var _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDemo = ref.watch(demoDataEnabledProvider);

    return Scaffold(
      appBar: AppBar(toolbarHeight: 64, title: const BrandLogo()),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          AppSearchBar(
            controller: _search,
            hintText: 'Search products',
            onChanged: (value) => setState(() => _query = value.trim()),
          ),
          if (isDemo) ...[
            const SizedBox(height: AppSpacing.md),
            const StatusStrip(
              icon: Icons.science_outlined,
              message: 'Demo data. Not real products, prices or stock.',
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          if (_query.isEmpty) _categories() else _results(isDemo),
        ],
      ),
    );
  }

  Widget _categories() {
    return ref
        .watch(categoriesProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => const _LoadError('Could not load categories.'),
          data: (result) => switch (result) {
            Err(:final failure) => _LoadError(failure.message),
            Ok(value: []) => const EmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'No categories yet',
              message: 'They will appear once the catalogue is set up.',
            ),
            Ok(value: final categories) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: 'Categories',
                  actionLabel: 'See all',
                  onAction: widget.onOpenProducts,
                ),
                const SizedBox(height: AppSpacing.md),
                CategoryGrid(
                  categories: categories,
                  onSelected: (_) => widget.onOpenProducts(),
                ),
              ],
            ),
          },
        );
  }

  Widget _results(bool isDemo) {
    final showQuantity = ref.watch(canViewStockQuantityProvider);

    return ref
        .watch(productSearchProvider(_query))
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => const _LoadError('Could not search products.'),
          data: (result) => switch (result) {
            Err(:final failure) => _LoadError(failure.message),
            Ok(value: []) => const EmptyState(
              icon: Icons.search_off,
              title: 'No products found',
              message: 'Try another name or category.',
            ),
            Ok(value: final products) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final product in products)
                  ProductCard(
                    key: ValueKey(product.id),
                    product: product,
                    showQuantity: showQuantity,
                    isDemo: isDemo,
                  ),
              ],
            ),
          },
        );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => EmptyState(
    icon: Icons.error_outline,
    title: 'Something went wrong',
    message: message,
  );
}
