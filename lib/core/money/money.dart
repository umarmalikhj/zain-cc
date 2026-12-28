/// An amount in Indian rupees, held as whole paise to avoid rounding drift.
final class Money implements Comparable<Money> {
  const Money.fromPaise(this.paise);

  static const zero = Money.fromPaise(0);

  final int paise;

  Money operator +(Money other) => Money.fromPaise(paise + other.paise);

  Money operator -(Money other) => Money.fromPaise(paise - other.paise);

  @override
  int compareTo(Money other) => paise.compareTo(other.paise);

  @override
  bool operator ==(Object other) => other is Money && other.paise == paise;

  @override
  int get hashCode => paise.hashCode;

  @override
  String toString() => 'Money($paise paise)';
}
