import '../money/money.dart';

/// A non-negative quantity held as whole thousandths, so that 2.5 metres is
/// exactly 2500.
final class Quantity implements Comparable<Quantity> {
  Quantity.fromThousandths(this.thousandths) {
    if (thousandths < 0) {
      throw ArgumentError.value(thousandths, 'thousandths', 'is negative');
    }
  }

  final int thousandths;

  /// Price of this quantity at [unitPrice], rounded half up to the paisa.
  Money lineTotal(Money unitPrice) {
    if (unitPrice.paise < 0) {
      throw ArgumentError.value(unitPrice.paise, 'unitPrice', 'is negative');
    }
    final scaled =
        BigInt.from(unitPrice.paise) * BigInt.from(thousandths) +
        BigInt.from(500);
    return Money.fromPaise((scaled ~/ BigInt.from(1000)).toInt());
  }

  @override
  int compareTo(Quantity other) => thousandths.compareTo(other.thousandths);

  @override
  bool operator ==(Object other) =>
      other is Quantity && other.thousandths == thousandths;

  @override
  int get hashCode => thousandths.hashCode;

  @override
  String toString() => 'Quantity($thousandths/1000)';
}
