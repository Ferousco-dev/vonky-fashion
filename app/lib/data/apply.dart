import 'dart:convert';

import 'package:sqlite3/common.dart';

import 'op.dart';

/// Turns one change into rows the screens read. The same code runs for a
/// change made here and one that arrived from another device, and running
/// it twice gives the same result.
///
/// [mine] is true for a change made on this device: its photo still has to
/// be sent. A photo from another device is already on the server.
void applyOp(CommonDatabase db, Op op, {required bool mine}) {
  final p = op.payload;
  switch (op.kind) {
    case Kinds.clientAdd:
      db.execute(
        'INSERT OR IGNORE INTO clients (id, name, phone, age_group, created_at) '
        'VALUES (?, ?, ?, ?, ?)',
        [op.entityId, p['name'], p['phone'], p['age_group'], op.createdAt],
      );
    case Kinds.clientEdit:
      db.execute(
        'UPDATE clients SET name = coalesce(?, name), '
        'phone = coalesce(?, phone), age_group = coalesce(?, age_group), '
        'archived = coalesce(?, archived) WHERE id = ?',
        [
          p['name'],
          p['phone'],
          p['age_group'],
          switch (p['archived']) {
            true => 1,
            false => 0,
            _ => null,
          },
          op.entityId,
        ],
      );
    case Kinds.garmentAdd:
      db.execute(
        'INSERT OR IGNORE INTO garments '
        '(id, client_id, name, kind, photo_id, note, amount, amount_at, '
        'created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          op.entityId,
          p['client_id'],
          p['name'],
          p['kind'],
          p['photo_id'],
          p['note'],
          p['amount'],
          p['amount'] == null ? null : op.createdAt,
          op.createdAt,
        ],
      );
      if (p['photo_id'] != null) {
        _photo(db, p['photo_id']! as String, op, mine);
      }
    case Kinds.garmentEdit:
      // The newest edit wins, whatever order the edits arrive in.
      db.execute(
        'UPDATE garments SET amount = ?1, amount_at = ?2 WHERE id = ?3 '
        'AND (amount_at IS NULL OR amount_at <= ?2)',
        [p['amount'], op.createdAt, op.entityId],
      );
    case Kinds.receiptAdd:
      // Only ever added, like sizes: an edited receipt is a new version
      // and the earlier ones stay.
      db.execute(
        'INSERT OR IGNORE INTO receipts (id, garment_id, body, created_at) '
        'VALUES (?, ?, ?, ?)',
        [op.entityId, p['garment_id'], jsonEncode(p), op.createdAt],
      );
    case Kinds.measurementAdd:
      // Only ever added. There is no statement anywhere that changes a row
      // in this table, so one measurement can never replace another.
      db.execute(
        'INSERT OR IGNORE INTO measurements '
        '(id, garment_id, parent_id, unit, vals, note, device_id, created_at) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
        [
          op.entityId,
          p['garment_id'],
          p['parent_id'],
          p['unit'],
          jsonEncode(p['values']),
          p['note'],
          op.deviceId,
          op.createdAt,
        ],
      );
    case Kinds.photoAdd:
      _photo(db, p['photo_id']! as String, op, mine);
  }
}

void _photo(CommonDatabase db, String id, Op op, bool mine) => db.execute(
  'INSERT OR IGNORE INTO photos (id, garment_id, created_at, uploaded) '
  'VALUES (?, ?, ?, ?)',
  [
    id,
    op.kind == Kinds.photoAdd ? op.payload['garment_id'] : op.entityId,
    op.createdAt,
    mine ? 0 : 1,
  ],
);
