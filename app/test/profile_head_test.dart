import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vonky_measure/app/scope.dart';
import 'package:vonky_measure/data/drafts.dart';
import 'package:vonky_measure/data/ledger.dart';
import 'package:vonky_measure/data/local_db.dart';
import 'package:vonky_measure/data/photo_disk.dart';
import 'package:vonky_measure/data/prefs.dart';
import 'package:vonky_measure/data/store.dart';
import 'package:vonky_measure/features/you/cover.dart';
import 'package:vonky_measure/features/you/profile_head.dart';

void main() {
  testWidgets('the cover runs the full width of the page', (tester) async {
    final folder = Directory.systemTemp.createTempSync('vonky_head');
    addTearDown(() => folder.deleteSync(recursive: true));
    final db = LocalDb.inMemory();
    final store = Store(Ledger(db));
    await tester.pumpWidget(
      MaterialApp(
        home: AppScope(
          store: store,
          files: DiskPhotos(folder),
          drafts: Drafts(store),
          prefs: Prefs(db),
          sync: null,
          child: Column(
            children: [ProfileHead(line: '2 cloths', onTap: () {})],
          ),
        ),
      ),
    );
    final cover = find.byType(Cover);
    expect(tester.getSize(cover).width, 800);
  });
}
