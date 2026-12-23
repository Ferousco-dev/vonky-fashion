import 'models.dart';
import 'store.dart';

/// A person cloths are made for, with a few totals about them.
class Customer {
  const Customer({
    required this.id,
    required this.name,
    this.phone,
    this.ageGroup,
    required this.cloths,
    this.total,
    this.lastAt,
    required this.createdAt,
  });

  factory Customer.fromRow(Map<String, Object?> r) => Customer(
    id: r['id']! as String,
    name: r['name']! as String,
    phone: r['phone'] as String?,
    ageGroup: r['age_group'] as String?,
    cloths: r['cloths']! as int,
    total: r['total'] as int?,
    lastAt: r['last_at'] as int?,
    createdAt: r['created_at']! as int,
  );

  final String id;
  final String name;
  final String? phone;
  final String? ageGroup;

  /// How many cloths they have.
  final int cloths;

  /// All their agreed amounts added up, in naira. Null when none was set.
  final int? total;

  /// When their newest cloth was added, in milliseconds.
  final int? lastAt;
  final int createdAt;
}

const _customer =
    'SELECT c.id, c.name, c.phone, c.age_group, c.created_at, '
    'count(g.id) AS cloths, sum(g.amount) AS total, '
    'max(g.created_at) AS last_at FROM clients c '
    'LEFT JOIN garments g ON g.client_id = c.id WHERE c.archived = 0 ';

/// What was typed, safe to put inside a LIKE.
String _safe(String typed) =>
    typed.trim().replaceAllMapped(RegExp('[!%_]'), (m) => '!${m[0]}');

/// Reading customers. All of it is on the device, so it is instant.
extension Customers on Store {
  /// Everyone, by name. Searches the name and the phone number.
  List<Customer> customers({String search = ''}) => [
    for (final row in ledger.db.select(
      "$_customer AND (c.name LIKE ? ESCAPE '!' OR c.phone LIKE ? ESCAPE '!') "
      'GROUP BY c.id ORDER BY lower(c.name), c.id',
      ['%${_safe(search)}%', '%${_safe(search)}%'],
    ))
      Customer.fromRow(row),
  ];

  Customer? customer(String id) {
    final rows = ledger.db.select('$_customer AND c.id = ? GROUP BY c.id', [
      id,
    ]);
    return rows.isEmpty ? null : Customer.fromRow(rows.first);
  }

  /// People whose name, or a word in it, starts with what was typed. Names
  /// that start with it come first, then whoever was sewn for most lately.
  List<Customer> named(String typed, {int limit = 5}) {
    final start = _safe(typed);
    if (start.isEmpty) return const [];
    return [
      for (final row in ledger.db.select(
        "$_customer AND (c.name LIKE ? ESCAPE '!' OR c.name LIKE ? ESCAPE '!') "
        "GROUP BY c.id ORDER BY (c.name LIKE ? ESCAPE '!') DESC, "
        'last_at DESC, lower(c.name) LIMIT ?',
        ['$start%', '% $start%', '$start%', limit],
      ))
        Customer.fromRow(row),
    ];
  }

  /// One customer's cloths, newest first.
  List<Piece> piecesOf(String clientId) => [
    for (final piece in pieces())
      if (piece.clientId == clientId) piece,
  ];
}
