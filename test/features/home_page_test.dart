import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zain_electricals/app/theme/app_theme.dart';
import 'package:zain_electricals/core/environment/app_environment.dart';
import 'package:zain_electricals/core/errors/result.dart';
import 'package:zain_electricals/core/money/format_rupees.dart';
import 'package:zain_electricals/core/money/money.dart';
import 'package:zain_electricals/core/permissions/permissions.dart';
import 'package:zain_electricals/features/catalogue/domain/catalogue.dart';
import 'package:zain_electricals/features/catalogue/presentation/catalogue_providers.dart';
import 'package:zain_electricals/features/catalogue/presentation/category_grid.dart';
import 'package:zain_electricals/features/dashboard/presentation/home_page.dart';

void main() {
  Future<void> pumpHome(
    WidgetTester tester, {
    bool demo = true,
    bool canViewQuantity = false,
    Size size = const Size(360, 800),
    double textScale = 1,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          demoDataEnabledProvider.overrideWithValue(demo),
          canViewStockQuantityProvider.overrideWithValue(canViewQuantity),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: HomePage(onOpenProducts: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> search(WidgetTester tester, String query) async {
    await tester.enterText(find.byType(TextField), query);
    await tester.pumpAndSettle();
  }

  test('demo data is limited to non-release development builds', () {
    for (final environment in AppEnvironment.values) {
      for (final isRelease in [true, false]) {
        for (final requested in [true, false]) {
          expect(
            demoDataAllowed(
              requested: requested,
              isRelease: isRelease,
              environment: environment,
            ),
            requested &&
                !isRelease &&
                environment == AppEnvironment.development,
          );
        }
      }
    }
  });

  test('rupees use Indian digit grouping', () {
    expect(formatRupees(Money.zero), '₹0');
    expect(formatRupees(const Money.fromPaise(13550)), '₹135.50');
    expect(formatRupees(const Money.fromPaise(145000)), '₹1,450');
    expect(formatRupees(const Money.fromPaise(1234567805)), '₹1,23,45,678.05');
  });

  testWidgets('without demo data the empty states show', (tester) async {
    await pumpHome(tester, demo: false);

    expect(find.text('No categories yet'), findsOneWidget);
    expect(find.textContaining('Demo data'), findsNothing);

    await search(tester, 'wire');
    expect(find.text('No products found'), findsOneWidget);
  });

  testWidgets('demo data is labelled and shows categories', (tester) async {
    await pumpHome(tester);

    expect(find.textContaining('Demo data'), findsOneWidget);
    expect(find.text('Wires & Cables'), findsOneWidget);
    expect(find.textContaining('Sample'), findsNothing);
  });

  testWidgets('search shows price and status but not quantity', (tester) async {
    await pumpHome(tester);
    await search(tester, 'copper 2.5');

    expect(find.text('Sample Copper wire 2.5 sq mm, 90 m'), findsOneWidget);
    expect(find.text('₹2,280 / roll'), findsOneWidget);
    expect(find.text('Low stock'), findsOneWidget);
    expect(find.text('DEMO'), findsOneWidget);
    expect(find.textContaining('Quantity'), findsNothing);
  });

  testWidgets('permission reveals the exact quantity', (tester) async {
    await pumpHome(tester, canViewQuantity: true);
    await search(tester, 'copper 2.5');

    expect(find.text('Quantity: 3 roll'), findsOneWidget);
  });

  testWidgets('clearing the search brings the categories back', (tester) async {
    await pumpHome(tester);
    await search(tester, 'socket');
    expect(find.text('Out of stock'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();

    expect(find.byType(CategoryGrid), findsOneWidget);
  });

  // An overflowing widget fails a test by itself.
  for (final textScale in [1.0, 1.5, 2.0]) {
    testWidgets('fits a 320 wide screen at text scale $textScale', (
      tester,
    ) async {
      await pumpHome(tester, size: const Size(320, 568), textScale: textScale);

      final label = find.text('Water Heaters & Home Appliances');
      await tester.scrollUntilVisible(
        label,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.getSize(label).width, lessThanOrEqualTo(320));

      await tester.drag(find.byType(ListView), const Offset(0, 2000));
      await tester.pumpAndSettle();
      await search(tester, 'water');
      expect(find.text('Low stock'), findsOneWidget);
    });
  }

  test('stock statuses are all covered by the demo data', () async {
    final container = ProviderContainer(
      overrides: [demoDataEnabledProvider.overrideWithValue(true)],
    );
    addTearDown(container.dispose);

    final result = await container
        .read(catalogueRepositoryProvider)
        .search('sample');

    expect(
      (result as Ok<List<Product>>).value.map((p) => p.stockStatus).toSet(),
      StockStatus.values.toSet(),
    );
  });
}
