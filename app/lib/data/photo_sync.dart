import 'api.dart';
import 'ledger.dart';
import 'photo_files.dart';

/// The photo queue. Photos taken here wait until they are sent; photos from
/// other devices are fetched when they are missing. Both carry on next time
/// after a failure, and neither sends or fetches a photo twice.
class PhotoSync {
  PhotoSync(this.ledger, this.files, this.api);

  final Ledger ledger;
  final PhotoFiles files;
  final SyncApi api;

  /// uploaded: 0 waiting, 1 on the server, 2 the server will not take it.
  List<String> _ids(int uploaded) => [
    for (final row in ledger.db.select(
      'SELECT id FROM photos WHERE uploaded = ? ORDER BY created_at DESC',
      [uploaded],
    ))
      row['id']! as String,
  ];

  void _mark(String id, int uploaded) => ledger.db.execute(
    'UPDATE photos SET uploaded = ? WHERE id = ?',
    [uploaded, id],
  );

  Future<void> upload() async {
    for (final id in _ids(0)) {
      final bytes = await files.read(id);
      if (bytes == null) continue;
      try {
        await api.putPhoto(id, bytes);
        _mark(id, 1);
      } on ApiProblem catch (problem) {
        // A photo the server refuses must not hold up the ones behind it.
        if (problem.code != 'too_large' && problem.code != 'unsupported_type') {
          rethrow;
        }
        _mark(id, 2);
      }
    }
  }

  Future<void> download() async {
    // Also a photo this phone took but no longer holds, as after logging
    // out and back in: its file is gone here, so it comes from the server.
    for (final id in [..._ids(1), ..._ids(0)]) {
      if (files.has(id)) continue;
      // Null means the other device has not sent it yet. Try again later.
      final bytes = await api.getPhoto(id);
      if (bytes == null) continue;
      files.save(id, bytes);
      _mark(id, 1);
    }
  }
}
