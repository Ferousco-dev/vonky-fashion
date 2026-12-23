import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/common.dart';

import 'local_db.dart';
import 'photo_disk.dart';
import 'photo_files.dart';

/// Where a phone or computer keeps its work: a database file and a folder
/// of photos in the app's own folder.
Future<(CommonDatabase, PhotoFiles)> openStorage() async {
  final folder = await getApplicationSupportDirectory();
  return (
    LocalDb.open(p.join(folder.path, 'vonky.db')),
    DiskPhotos(Directory(p.join(folder.path, 'photos'))) as PhotoFiles,
  );
}
