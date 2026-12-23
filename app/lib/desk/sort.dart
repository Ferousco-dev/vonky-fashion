import '../data/customers.dart';
import '../data/models.dart';

/// The rows in the order asked for. Names sort without minding capitals;
/// a cloth with no price counts as nothing.
List<Piece> sorted(List<Piece> rows, String by, {required bool up}) {
  int compare(Piece a, Piece b) => switch (by) {
    'customer' => a.clientName.toLowerCase().compareTo(
      b.clientName.toLowerCase(),
    ),
    'cloth' => a.kind.toLowerCase().compareTo(b.kind.toLowerCase()),
    'amount' => (a.amount ?? 0).compareTo(b.amount ?? 0),
    'sizes' => a.versions.compareTo(b.versions),
    _ => (a.createdAt ?? 0).compareTo(b.createdAt ?? 0),
  };
  return [...rows]..sort((a, b) => up ? compare(a, b) : compare(b, a));
}

/// Customers in the order asked for: by name, cloths, total or last cloth.
List<Customer> sortedCustomers(
  List<Customer> rows,
  String by, {
  required bool up,
}) {
  int compare(Customer a, Customer b) => switch (by) {
    'cloths' => a.cloths.compareTo(b.cloths),
    'total' => (a.total ?? 0).compareTo(b.total ?? 0),
    'last' => (a.lastAt ?? 0).compareTo(b.lastAt ?? 0),
    _ => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
  };
  return [...rows]..sort((a, b) => up ? compare(a, b) : compare(b, a));
}
