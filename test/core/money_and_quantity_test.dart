import 'package:flutter_test/flutter_test.dart';
import 'package:zain_electricals/core/money/money.dart';
import 'package:zain_electricals/core/quantity/quantity.dart';

void main() {
  test('money adds and subtracts in whole paise', () {
    const price = Money.fromPaise(10);
    const other = Money.fromPaise(20);

    expect(price + other, const Money.fromPaise(30));
    expect(price - other, const Money.fromPaise(-10));
  });

  test('line total multiplies price by thousandths', () {
    final total = Quantity.fromThousandths(2500).lineTotal(
      const Money.fromPaise(1999),
    );

    expect(total, const Money.fromPaise(4998));
  });

  test('line total rounds half up and below half down', () {
    const price = Money.fromPaise(1);

    expect(Quantity.fromThousandths(499).lineTotal(price), Money.zero);
    expect(
      Quantity.fromThousandths(500).lineTotal(price),
      const Money.fromPaise(1),
    );
  });

  test('line total stays exact past the 64-bit intermediate limit', () {
    final total = Quantity.fromThousandths(10000000).lineTotal(
      const Money.fromPaise(1000000000000),
    );

    expect(total, const Money.fromPaise(10000000000000000));
  });

  test('negative amounts are rejected', () {
    expect(() => Quantity.fromThousandths(-1), throwsArgumentError);
    expect(
      () => Quantity.fromThousandths(1).lineTotal(const Money.fromPaise(-1)),
      throwsArgumentError,
    );
  });
}
