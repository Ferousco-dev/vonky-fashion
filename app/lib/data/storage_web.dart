import 'package:sqlite3/wasm.dart';

import 'local_db.dart';
import 'photo_files.dart';
import 'photo_web.dart';

/// Where a browser keeps its work: the same database, held in the
/// browser's storage, and photos beside it. Both stay between visits.
Future<(CommonDatabase, PhotoFiles)> openStorage() async {
  final sqlite = await WasmSqlite3.loadFromUrl(Uri.parse('sqlite3.wasm'));
  final kept = await IndexedDbFileSystem.open(dbName: 'vonky');
  sqlite.registerVirtualFileSystem(kept, makeDefault: true);
  return (
    LocalDb.prepare(sqlite.open('/vonky.db')),
    await WebPhotos.open() as PhotoFiles,
  );
}
