import '../../../core/errors/result.dart';
import '../../../core/money/money.dart';
import '../../../core/quantity/quantity.dart';

enum StockStatus { inStock, lowStock, outOfStock }

final class CatalogueCategory {
  const CatalogueCategory({required this.id, required this.name});

  final String id;
  final String name;
}

final class Product {
  const Product({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.unit,
    required this.price,
    required this.stockStatus,
    this.stockQuantity,
  });

  final String id;
  final String name;
  final String categoryId;
  final String unit;
  final Money price;
  final StockStatus stockStatus;

  /// Null when unknown. Show only to people permitted to see quantities.
  final Quantity? stockQuantity;
}

/// Read access to the catalogue. It offers no way to change stock or prices.
abstract interface class CatalogueRepository {
  Future<Result<List<CatalogueCategory>>> categories();

  /// Products whose name or category contains every word of [query].
  Future<Result<List<Product>>> search(String query);
}
