import 'apply.dart';
import 'ledger.dart';
import 'local_db.dart';
import 'op.dart';

/// Starting over on this device: when joining a shop, and when logging out.
extension LedgerReset on Ledger {
  /// Marks everything as not sent yet, so work done before joining a shop
  /// goes up to it.
  void sendAllAgain() {
    LocalDb.transaction(db, () {
      db.execute('UPDATE ops SET seq = NULL');
      db.execute('UPDATE photos SET uploaded = 0 WHERE uploaded = 1');
      db.execute("UPDATE meta SET value = '0' WHERE key = 'cursor'");
    });
    restarts++;
    revision.value++;
  }

  /// Throws away the copy of the team's work and reads it all again from
  /// the server, keeping what has not been sent yet. Used when what you may
  /// see changes, and to drop changes the server [refused].
  void resync({Iterable<String> refused = const []}) {
    LocalDb.transaction(db, () {
      for (final id in refused) {
        db.execute('DELETE FROM ops WHERE op_id = ?', [id]);
      }
      db.execute('DELETE FROM ops WHERE seq IS NOT NULL');
      for (final table in const [
        'clients',
        'garments',
        'measurements',
        'receipts',
      ]) {
        db.execute('DELETE FROM $table');
      }
      db.execute("UPDATE meta SET value = '0' WHERE key = 'cursor'");
      for (final row in db.select('SELECT * FROM ops ORDER BY n')) {
        applyOp(db, Op.fromRow(row), mine: true);
      }
    });
    restarts++;
    revision.value++;
  }

  /// Removes every cloth, size and change from this device. Gives back the
  /// photo ids so their files can be deleted. Used when you log out.
  List<String> wipe() {
    final photos = [
      for (final row in db.select('SELECT id FROM photos')) row['id'] as String,
    ];
    LocalDb.transaction(db, () {
      for (final table in const [
        'ops',
        'clients',
        'garments',
        'measurements',
        'receipts',
        'photos',
        'drafts',
      ]) {
        db.execute('DELETE FROM $table');
      }
      db.execute("UPDATE meta SET value = '0' WHERE key = 'cursor'");
    });
    restarts++;
    revision.value++;
    return photos;
  }
}
