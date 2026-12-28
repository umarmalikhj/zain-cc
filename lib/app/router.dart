import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/settings/presentation/more_page.dart';
import '../shared/widgets/brand_wordmark.dart';
import '../shared/widgets/placeholder_page.dart';
import 'app_shell.dart';

/// Route paths. Screens navigate with these, never with string literals.
abstract final class AppRoutes {
  static const home = '/';
  static const products = '/products';
  static const quotes = '/quotes';
  static const more = '/more';
}

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const PlaceholderPage(
                  title: BrandWordmark(),
                  message: 'The home screen is not built yet.',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.products,
                builder: (context, state) => const PlaceholderPage.named(
                  'Products',
                  message: 'The product catalogue is not built yet.',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.quotes,
                builder: (context, state) => const PlaceholderPage.named(
                  'Quotes',
                  message: 'Quotations are not built yet.',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.more,
                builder: (context, state) => const MorePage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
