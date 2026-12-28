import '../../../core/errors/result.dart';
import '../domain/catalogue.dart';

/// Used until the real catalogue exists.
final class EmptyCatalogueRepository implements CatalogueRepository {
  const EmptyCatalogueRepository();

  @override
  Future<Result<List<CatalogueCategory>>> categories() async => const Ok([]);

  @override
  Future<Result<List<Product>>> search(String query) async => const Ok([]);
}
