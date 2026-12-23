import 'package:sqlite3/common.dart';

/// A browser has no files: it opens its database in storage_web.dart.
CommonDatabase openFile(String path) => throw UnsupportedError('no files here');

CommonDatabase openMemory() => throw UnsupportedError('no files here');
