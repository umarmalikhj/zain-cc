import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the signed-in person may see exact stock quantities.
///
/// Always false until accounts and roles exist, so that nothing is shown by
/// default.
final canViewStockQuantityProvider = Provider<bool>((ref) => false);
