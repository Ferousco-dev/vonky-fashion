import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vonky_measure/app/scope.dart';
import 'package:vonky_measure/data/drafts.dart';
import 'package:vonky_measure/data/ledger.dart';
import 'package:vonky_measure/data/local_db.dart';
import 'package:vonky_measure/data/models.dart';
import 'package:vonky_measure/data/photo_disk.dart';
import 'package:vonky_measure/data/prefs.dart';
import 'package:vonky_measure/data/store.dart';
import 'package:vonky_measure/desk/desk_shell.dart';

/// The desktop app in a window [width] wide, with one customer who has one
/// cloth, priced at [amount]. Returns its store.
Future<Store> openDesk(
  WidgetTester tester, {
  double width = 1280,
  int amount = 25000,
}) async {
  tester.view.physicalSize = Size(width, 720);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final folder = Directory.systemTemp.createTempSync('vonky_desk');
  addTearDown(() => folder.deleteSync(recursive: true));
  final db = LocalDb.inMemory();
  final store = Store(Ledger(db));
  final id = store.addPiece(
    clientName: 'Ada Obi',
    phone: '+234 803 123 4567',
    ageGroup: 'adult',
    kind: 'Agbada',
    photoId: Ledger.newId(),
    amount: amount,
  );
  store.addMeasurement(garmentId: id, sizes: const Sizes('in', {'bust': 36}));
  await tester.pumpWidget(
    AppScope(
      store: store,
      files: DiskPhotos(folder),
      drafts: Drafts(store),
      prefs: Prefs(db),
      sync: null,
      child: MaterialApp(
        theme: ThemeData(fontFamily: 'Satoshi'),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: Material(child: child),
        ),
        home: const DeskShell(),
      ),
    ),
  );
  await settle(tester);
  return store;
}

/// The skeleton photos never stop moving, so this waits a fixed time.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> click(WidgetTester tester, Finder what) async {
  await tester.tap(what);
  await settle(tester);
}

/// Presses [key], with [hold] kept down if given.
Future<void> press(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  LogicalKeyboardKey? hold,
}) async {
  if (hold != null) await tester.sendKeyDownEvent(hold);
  await tester.sendKeyEvent(key);
  if (hold != null) await tester.sendKeyUpEvent(hold);
  await settle(tester);
}
