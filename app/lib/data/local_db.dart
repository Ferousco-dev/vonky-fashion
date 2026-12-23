import 'package:sqlite3/common.dart';

import 'db_open_stub.dart' if (dart.library.io) 'db_open_io.dart' as opener;

/// The database on this device. The app reads and writes here first, so it
/// works with no connection.
abstract final class LocalDb {
  static CommonDatabase open(String path) => prepare(opener.openFile(path));

  static CommonDatabase inMemory() => prepare(opener.openMemory());

  /// Brings a database, wherever it lives, up to the newest shape.
  static CommonDatabase prepare(CommonDatabase db) {
    db.execute('PRAGMA foreign_keys = ON');
    final version = db.select('PRAGMA user_version').first.values.first as int;
    for (var v = version; v < _migrations.length; v++) {
      transaction(db, () {
        db.execute(_migrations[v]);
        db.execute('PRAGMA user_version = ${v + 1}');
      });
    }
    return db;
  }

  /// Runs [work] so that either all of it is saved or none of it.
  static T transaction<T>(CommonDatabase db, T Function() work) {
    db.execute('BEGIN IMMEDIATE');
    try {
      final result = work();
      db.execute('COMMIT');
      return result;
    } catch (_) {
      db.execute('ROLLBACK');
      rethrow;
    }
  }

  /// Add new steps at the end. Never edit a step that has shipped.
  static const _migrations = [
    '''
    CREATE TABLE meta (key TEXT PRIMARY KEY, value TEXT NOT NULL);

    -- The device ledger: every change, in the order it happened here.
    -- seq is empty until the server has the change.
    CREATE TABLE ops (
      n INTEGER PRIMARY KEY AUTOINCREMENT,
      op_id TEXT NOT NULL UNIQUE,
      device_id TEXT NOT NULL,
      kind TEXT NOT NULL,
      entity_id TEXT NOT NULL,
      payload TEXT NOT NULL,
      created_at INTEGER NOT NULL,
      seq INTEGER
    );
    CREATE INDEX ops_waiting ON ops (n) WHERE seq IS NULL;

    CREATE TABLE clients (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      phone TEXT,
      archived INTEGER NOT NULL DEFAULT 0,
      created_at INTEGER NOT NULL
    );

    CREATE TABLE garments (
      id TEXT PRIMARY KEY,
      client_id TEXT NOT NULL,
      name TEXT NOT NULL,
      note TEXT,
      created_at INTEGER NOT NULL
    );
    CREATE INDEX garments_client ON garments (client_id, created_at);

    -- One row per saved set of measurements. Rows are only ever added.
    CREATE TABLE measurements (
      id TEXT PRIMARY KEY,
      garment_id TEXT NOT NULL,
      parent_id TEXT,
      unit TEXT NOT NULL,
      vals TEXT NOT NULL,
      note TEXT,
      device_id TEXT NOT NULL,
      created_at INTEGER NOT NULL
    );
    CREATE INDEX measurements_garment ON measurements (garment_id, created_at);

    CREATE TABLE photos (
      id TEXT PRIMARY KEY,
      garment_id TEXT NOT NULL,
      created_at INTEGER NOT NULL,
      uploaded INTEGER NOT NULL DEFAULT 0
    );
    CREATE INDEX photos_garment ON photos (garment_id, created_at);
    ''',
    '''
    ALTER TABLE clients ADD COLUMN age_group TEXT;
    ALTER TABLE garments ADD COLUMN kind TEXT;
    ALTER TABLE garments ADD COLUMN photo_id TEXT;

    -- Edits in progress on this device. Unlike measurements, a draft is
    -- rewritten as you type. Closing the editor turns it into one new version.
    CREATE TABLE drafts (
      garment_id TEXT PRIMARY KEY,
      parent_id TEXT,
      unit TEXT NOT NULL,
      vals TEXT NOT NULL,
      updated_at INTEGER NOT NULL
    );
    ''',
    '''
    -- The amount agreed for a cloth, in whole naira, and when it was set.
    ALTER TABLE garments ADD COLUMN amount INTEGER;
    ALTER TABLE garments ADD COLUMN amount_at INTEGER;
    ''',
    '''
    -- Each time a cloth's receipt is finished, one row. Rows are only
    -- ever added, so earlier versions are kept.
    CREATE TABLE receipts (
      id TEXT PRIMARY KEY,
      garment_id TEXT NOT NULL,
      body TEXT NOT NULL,
      created_at INTEGER NOT NULL
    );
    CREATE INDEX receipts_garment ON receipts (garment_id, created_at);
    ''',
  ];
}
