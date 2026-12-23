import 'package:sqlite3/common.dart';
import 'package:sqlite3/sqlite3.dart';

/// A database in a file, on a phone or a computer.
CommonDatabase openFile(String path) => sqlite3.open(path);

CommonDatabase openMemory() => sqlite3.openInMemory();
