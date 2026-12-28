import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/environment/app_environment.dart';
import '../../../core/errors/result.dart';
import '../data/demo/demo_catalogue_repository.dart';
import '../data/empty_catalogue_repository.dart';
import '../domain/catalogue.dart';

/// Demo data needs `--dart-define=DEMO_DATA=true`, and is never available in
/// a release build or outside the development environment.
bool demoDataAllowed({
  required bool requested,
  required bool isRelease,
  required AppEnvironment environment,
}) =>
    requested && !isRelease && environment == AppEnvironment.development;

final demoDataEnabledProvider = Provider<bool>(
  (ref) => demoDataAllowed(
    requested: const bool.fromEnvironment('DEMO_DATA'),
    isRelease: kReleaseMode,
    environment: ref.watch(appEnvironmentProvider),
  ),
);

final catalogueRepositoryProvider = Provider<CatalogueRepository>(
  (ref) => ref.watch(demoDataEnabledProvider)
      ? const DemoCatalogueRepository()
      : const EmptyCatalogueRepository(),
);

final categoriesProvider = FutureProvider<Result<List<CatalogueCategory>>>(
  (ref) => ref.watch(catalogueRepositoryProvider).categories(),
);

final productSearchProvider = FutureProvider.autoDispose
    .family<Result<List<Product>>, String>(
      (ref, query) => ref.watch(catalogueRepositoryProvider).search(query),
    );
