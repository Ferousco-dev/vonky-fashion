import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vonky_measure/data/ledger.dart';
import 'package:vonky_measure/data/local_db.dart';
import 'package:vonky_measure/data/photo_disk.dart';
import 'package:vonky_measure/data/prefs.dart';

void main() {
  test('a name is tidied, kept, and still there for a new reader', () {
    final db = LocalDb.inMemory();
    expect(Prefs(db).setName('  Ada    Obi '), isTrue);
    expect(Prefs(db).name, 'Ada Obi');
  });

  test('an empty name is refused and the old one stays', () {
    final prefs = Prefs(LocalDb.inMemory())..setName('Ada');
    expect(prefs.setName('   '), isFalse);
    expect(prefs.name, 'Ada');
  });

  test('a very long name is cut to the limit', () {
    final prefs = Prefs(LocalDb.inMemory())..setName('a' * 300);
    expect(prefs.name.length, Prefs.nameLimit);
  });

  test('a new picture gives back the one it replaced', () {
    final prefs = Prefs(LocalDb.inMemory());
    final first = Ledger.newId();
    final second = Ledger.newId();
    expect(prefs.setPhoto(first), isNull);
    expect(prefs.setPhoto(second), first);
    expect(prefs.photoId, second);
  });

  test('reduce motion is off at first, remembered, and tells listeners', () {
    final db = LocalDb.inMemory();
    final prefs = Prefs(db);
    var told = 0;
    prefs.changed.addListener(() => told++);
    expect(prefs.reduceMotion, isFalse);
    prefs.reduceMotion = true;
    expect(Prefs(db).reduceMotion, isTrue);
    expect(told, 1);
  });

  test('removing a photo deletes only that file', () {
    final folder = Directory.systemTemp.createTempSync('vonky-photos');
    addTearDown(() => folder.deleteSync(recursive: true));
    final files = DiskPhotos(folder);
    final gone = Ledger.newId();
    final kept = Ledger.newId();
    files.save(gone, Uint8List.fromList([1]));
    files.save(kept, Uint8List.fromList([2]));
    files.remove(gone);
    files.remove('../not-an-id');
    expect(files.has(gone), isFalse);
    expect(files.has(kept), isTrue);
  });
}
