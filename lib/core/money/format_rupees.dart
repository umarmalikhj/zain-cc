import 'money.dart';

/// Formats with Indian digit grouping, such as ₹1,23,456.50.
///
/// Paise are left out when there are none.
String formatRupees(Money amount) {
  final total = amount.paise.abs();
  final paise = total % 100;
  var rupees = (total ~/ 100).toString();

  if (rupees.length > 3) {
    var head = rupees.substring(0, rupees.length - 3);
    final groups = <String>[rupees.substring(rupees.length - 3)];
    while (head.length > 2) {
      groups.insert(0, head.substring(head.length - 2));
      head = head.substring(0, head.length - 2);
    }
    groups.insert(0, head);
    rupees = groups.join(',');
  }

  final sign = amount.paise < 0 ? '-' : '';
  final fraction = paise == 0 ? '' : '.${paise.toString().padLeft(2, '0')}';
  return '$sign₹$rupees$fraction';
}
