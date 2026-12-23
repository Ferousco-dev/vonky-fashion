import 'dart:convert';

import 'local_db.dart';
import 'models.dart';
import 'store.dart';

/// Edits in progress. The form writes here as you type, so nothing is lost
/// if the app closes. Leaving the editor turns the draft into one new
/// version; the versions before it are never touched.
class Drafts {
  Drafts(this.store);

  final Store store;

  void save(String garmentId, String? parentId, Sizes sizes) =>
      store.ledger.db.execute(
        'INSERT INTO drafts (garment_id, parent_id, unit, vals, updated_at) '
        'VALUES (?, ?, ?, ?, ?) ON CONFLICT (garment_id) DO UPDATE SET '
        'parent_id = excluded.parent_id, unit = excluded.unit, '
        'vals = excluded.vals, updated_at = excluded.updated_at',
        [
          garmentId,
          parentId,
          sizes.unit,
          jsonEncode(sizes.values),
          DateTime.now().millisecondsSinceEpoch,
        ],
      );

  /// Makes the draft a new version, unless it is empty or changes nothing.
  /// Returns true when a version was added.
  bool commit(String garmentId) {
    final db = store.ledger.db;
    return LocalDb.transaction(db, () {
      final rows = db.select('SELECT * FROM drafts WHERE garment_id = ?', [
        garmentId,
      ]);
      if (rows.isEmpty) return false;
      db.execute('DELETE FROM drafts WHERE garment_id = ?', [garmentId]);
      final draft = rows.first;
      final sizes = Sizes(
        draft['unit']! as String,
        Sizes.read(draft['vals']! as String),
      );
      final parentId = draft['parent_id'] as String?;
      final parent = store
          .versions(garmentId)
          .where((v) => v.id == parentId)
          .firstOrNull;
      if (sizes.values.isEmpty ||
          (parent != null && parent.sizes.same(sizes))) {
        return false;
      }
      _add(garmentId, parentId, sizes);
      return true;
    });
  }

  /// Finishes drafts left behind when the app was closed mid-edit.
  void commitAll() {
    final ids = [
      for (final row in store.ledger.db.select('SELECT garment_id FROM drafts'))
        row['garment_id']! as String,
    ];
    ids.forEach(commit);
  }

  // The ledger opens its own transaction; ours is already open here.
  void _add(String garmentId, String? parentId, Sizes sizes) => store.ledger
      .recordInside(garmentId: garmentId, parentId: parentId, sizes: sizes);
}
