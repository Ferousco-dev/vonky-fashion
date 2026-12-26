import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:sqlite3/common.dart';
import 'package:uuid/uuid.dart';

import 'apply.dart';
import 'local_db.dart';
import 'models.dart';
import 'op.dart';

/// The device's own record of every change. Changes are written here first
/// and sent to the server later, so nothing waits for a connection.
class Ledger {
  Ledger(this.db, {int Function()? clock})
    : _clock = clock ?? (() => DateTime.now().millisecondsSinceEpoch);

  final CommonDatabase db;
  final int Function() _clock;
  static const _uuid = Uuid();

  /// Goes up after every change, so screens know to read again.
  final revision = ValueNotifier<int>(0);

  /// Goes up each time this device's copy is thrown away to be read again.
  /// A reply asked for before that no longer says how far we have read.
  int restarts = 0;

  static String newId() => _uuid.v4();

  late final String deviceId =
      _meta('device_id') ?? _setMeta('device_id', newId());

  /// Saves a change made on this device and shows it straight away.
  Op record(String kind, String entityId, Map<String, Object?> payload) {
    final op = _make(kind, entityId, payload);
    LocalDb.transaction(db, () => _store(op));
    revision.value++;
    return op;
  }

  /// Adds a measurement from inside a transaction the caller already opened.
  void recordInside({
    required String garmentId,
    required String? parentId,
    required Sizes sizes,
  }) {
    _store(
      _make(Kinds.measurementAdd, newId(), {
        'garment_id': garmentId,
        'parent_id': parentId,
        'unit': sizes.unit,
        'values': sizes.values,
      }),
    );
    scheduleMicrotask(() => revision.value++);
  }

  Op _make(String kind, String entityId, Map<String, Object?> payload) => Op(
    opId: newId(),
    deviceId: deviceId,
    kind: kind,
    entityId: entityId,
    payload: payload,
    createdAt: _clock(),
  );

  /// Takes in changes from the server and remembers how far we have read.
  /// A change already held here is kept as it is.
  void receive(List<Op> ops, int cursor) {
    LocalDb.transaction(db, () {
      for (final op in ops) {
        if (!_store(op)) {
          db.execute('UPDATE ops SET seq = ? WHERE op_id = ? AND seq IS NULL', [
            op.seq,
            op.opId,
          ]);
        }
      }
      _setMeta('cursor', '$cursor');
    });
    if (ops.isNotEmpty) revision.value++;
  }

  /// Changes the server does not have yet, oldest first.
  List<Op> waiting({int limit = 50}) => [
    for (final row in db.select(
      'SELECT * FROM ops WHERE seq IS NULL ORDER BY n LIMIT ?',
      [limit],
    ))
      Op.fromRow(row),
  ];

  int get waitingCount =>
      db.select('SELECT count(*) AS c FROM ops WHERE seq IS NULL').first['c']
          as int;

  /// Notes that the server now has these changes.
  void markSent(Map<String, int> seqByOpId) {
    LocalDb.transaction(db, () {
      seqByOpId.forEach((opId, seq) {
        db.execute('UPDATE ops SET seq = ? WHERE op_id = ?', [seq, opId]);
      });
    });
    revision.value++;
  }

  int get cursor => int.parse(_meta('cursor') ?? '0');

  /// True when this change was new here.
  bool _store(Op op) {
    db.execute(
      'INSERT OR IGNORE INTO ops '
      '(op_id, device_id, kind, entity_id, payload, created_at, seq) '
      'VALUES (?, ?, ?, ?, ?, ?, ?)',
      [
        op.opId,
        op.deviceId,
        op.kind,
        op.entityId,
        jsonEncode(op.payload),
        op.createdAt,
        op.seq,
      ],
    );
    if (db.updatedRows == 0) return false;
    applyOp(db, op, mine: op.deviceId == deviceId);
    return true;
  }

  String? _meta(String key) {
    final rows = db.select('SELECT value FROM meta WHERE key = ?', [key]);
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  String _setMeta(String key, String value) {
    db.execute(
      'INSERT INTO meta (key, value) VALUES (?, ?) '
      'ON CONFLICT (key) DO UPDATE SET value = excluded.value',
      [key, value],
    );
    return value;
  }
}
