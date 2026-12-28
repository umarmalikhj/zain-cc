import '../../../../core/errors/result.dart';
import '../../../../core/money/money.dart';
import '../../../../core/quantity/quantity.dart';
import '../../domain/catalogue.dart';

/// Invented data for looking at the screens. Not the shop's inventory.
///
/// Held in memory only: it is never written to the database or a server.
final class DemoCatalogueRepository implements CatalogueRepository {
  const DemoCatalogueRepository();

  static const _categories = [
    CatalogueCategory(id: 'demo-wires', name: 'Wires & Cables'),
    CatalogueCategory(id: 'demo-switches', name: 'Switches & Sockets'),
    CatalogueCategory(id: 'demo-lighting', name: 'LED Lighting'),
    CatalogueCategory(id: 'demo-fans', name: 'Fans'),
    CatalogueCategory(id: 'demo-protection', name: 'Circuit Protection'),
    CatalogueCategory(id: 'demo-conduits', name: 'Conduits & Fittings'),
    CatalogueCategory(
      id: 'demo-appliances',
      name: 'Water Heaters & Home Appliances',
    ),
    CatalogueCategory(id: 'demo-tools', name: 'Tools & Testers'),
  ];

  static final _products = [
    _product('1', 'wires', 'Copper wire 1.5 sq mm, 90 m', 'roll', 145000, 24),
    _product('2', 'wires', 'Copper wire 2.5 sq mm, 90 m', 'roll', 228000, 3),
    _product('3', 'switches', 'Modular switch 6 A', 'pc', 4500, 180),
    _product('4', 'switches', 'Three-pin socket 16 A', 'pc', 13550, 0),
    _product('5', 'lighting', 'LED bulb 9 W', 'pc', 9900, 75),
    _product('6', 'lighting', 'LED batten 20 W, 4 ft', 'pc', 32000, 4),
    _product('7', 'fans', 'Ceiling fan 1200 mm', 'pc', 189900, 11),
    _product('8', 'protection', 'MCB single pole 16 A', 'pc', 17500, 42),
    _product('9', 'conduits', 'PVC conduit 25 mm, 3 m', 'length', 11000, 0),
    _product('10', 'appliances', 'Storage water heater 15 L', 'pc', 649900, 2),
    _product('11', 'tools', 'Line tester screwdriver', 'pc', 6000, 30),
  ];

  static Product _product(
    String id,
    String category,
    String name,
    String unit,
    int paise,
    int count,
  ) => Product(
    id: 'demo-$id',
    name: 'Sample $name',
    categoryId: 'demo-$category',
    unit: unit,
    price: Money.fromPaise(paise),
    stockStatus: switch (count) {
      0 => StockStatus.outOfStock,
      < 5 => StockStatus.lowStock,
      _ => StockStatus.inStock,
    },
    stockQuantity: Quantity.fromThousandths(count * 1000),
  );

  @override
  Future<Result<List<CatalogueCategory>>> categories() async =>
      const Ok(_categories);

  @override
  Future<Result<List<Product>>> search(String query) async {
    final words = query.toLowerCase().split(' ').where((w) => w.isNotEmpty);
    if (words.isEmpty) {
      return const Ok([]);
    }
    final names = {for (final c in _categories) c.id: c.name};
    return Ok([
      for (final product in _products)
        if (words.every(
          '${product.name} ${names[product.categoryId]}'.toLowerCase().contains,
        ))
          product,
    ]);
  }
}
