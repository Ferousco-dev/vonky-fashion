import 'ledger.dart';
import 'models.dart';
import 'op.dart';

const _piece =
    'SELECT g.*, c.name AS client_name, c.age_group, c.phone, '
    '(SELECT count(*) FROM measurements m WHERE m.garment_id = g.id) '
    'AS versions FROM garments g LEFT JOIN clients c ON c.id = g.client_id ';

/// What the screens use: plain reads, and writes that go through the ledger.
class Store {
  Store(this.ledger);

  final Ledger ledger;

  /// Cloths for the home grid, newest first. Searches the client and the kind.
  List<Piece> pieces({String search = ''}) {
    final like =
        '%${search.trim().replaceAllMapped(RegExp('[!%_]'), (m) => '!${m[0]}')}%';
    return [
      for (final row in ledger.db.select(
        "$_piece WHERE c.name LIKE ? ESCAPE '!' "
        "OR coalesce(g.kind, g.name) LIKE ? ESCAPE '!' "
        'ORDER BY g.created_at DESC, g.id',
        [like, like],
      ))
        Piece.fromRow(row),
    ];
  }

  Piece? piece(String id) {
    final rows = ledger.db.select('$_piece WHERE g.id = ?', [id]);
    return rows.isEmpty ? null : Piece.fromRow(rows.first);
  }

  /// Every saved set for a cloth, newest first.
  List<Version> versions(String garmentId) => [
    for (final row in ledger.db.select(
      'SELECT * FROM measurements WHERE garment_id = ? '
      'ORDER BY created_at DESC, id',
      [garmentId],
    ))
      Version.fromRow(row),
  ];

  /// Kinds of cloth used before, most recent first.
  List<String> kinds() => [
    for (final row in ledger.db.select(
      'SELECT kind FROM garments WHERE kind IS NOT NULL '
      'GROUP BY lower(kind) ORDER BY max(created_at) DESC LIMIT 12',
    ))
      row['kind']! as String,
  ];

  /// The parts measured the last time this kind of cloth was made, so a new
  /// form opens ready. Empty when this kind has not been measured before.
  List<String> partsFor(String kind) {
    final rows = ledger.db.select(
      'SELECT m.vals FROM measurements m '
      'JOIN garments g ON g.id = m.garment_id '
      'WHERE lower(coalesce(g.kind, g.name)) = lower(?) '
      'ORDER BY m.created_at DESC, m.id LIMIT 1',
      [kind.trim()],
    );
    return rows.isEmpty
        ? const []
        : Sizes.read(rows.first['vals']! as String).keys.toList();
  }

  /// Adds a cloth with its photo. A client with the same name is reused, so
  /// one person does not appear twice. Returns the cloth's id.
  String addPiece({
    required String clientName,

    /// The customer picked from the suggestions, when one was.
    String? knownId,
    String phone = '',

    /// False when this person may not change a customer's details.
    bool mayEdit = true,
    required String ageGroup,
    required String kind,
    required String photoId,
    int? amount,
  }) {
    final name = clientName.trim();
    final known = ledger.db.select(
      'SELECT id, phone FROM clients WHERE archived = 0 AND '
      '${knownId == null ? 'lower(name) = lower(?)' : 'id = ?'}',
      [knownId ?? name],
    );
    final String clientId;
    if (known.isEmpty) {
      clientId = Ledger.newId();
      ledger.record(Kinds.clientAdd, clientId, {
        'name': name,
        'age_group': ageGroup,
        if (phone.trim().isNotEmpty) 'phone': phone.trim(),
      });
    } else {
      clientId = known.first['id']! as String;
      // A number typed for someone we already know becomes their number.
      if (mayEdit &&
          phone.trim().isNotEmpty &&
          known.first['phone'] != phone.trim()) {
        ledger.record(Kinds.clientEdit, clientId, {'phone': phone.trim()});
      }
    }
    final id = Ledger.newId();
    ledger.record(Kinds.garmentAdd, id, {
      'client_id': clientId,
      'name': kind.trim(),
      'kind': kind.trim(),
      'photo_id': photoId,
      'amount': ?amount,
    });
    return id;
  }

  /// Changes the amount agreed for a cloth. Nothing is recorded when it
  /// is the same as before.
  void setAmount(String garmentId, int amount) {
    if (piece(garmentId)?.amount == amount) return;
    ledger.record(Kinds.garmentEdit, garmentId, {'amount': amount});
  }

  /// Saves a new set of measurements. [parentId] is the set it started from.
  String addMeasurement({
    required String garmentId,
    String? parentId,
    required Sizes sizes,
  }) {
    final id = Ledger.newId();
    ledger.record(Kinds.measurementAdd, id, {
      'garment_id': garmentId,
      'parent_id': parentId,
      'unit': sizes.unit,
      'values': sizes.values,
    });
    return id;
  }
}
