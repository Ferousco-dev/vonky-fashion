import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vonky_measure/app/pull_refresh.dart';
import 'package:vonky_measure/app/scope.dart';
import 'package:vonky_measure/app/while_allowed.dart';
import 'package:vonky_measure/data/drafts.dart';
import 'package:vonky_measure/data/ledger.dart';
import 'package:vonky_measure/data/local_db.dart';
import 'package:vonky_measure/data/photo_disk.dart';
import 'package:vonky_measure/data/prefs.dart';
import 'package:vonky_measure/data/store.dart';

void main() {
  Widget list(Future<void> Function()? onRefresh) => MaterialApp(
    home: Scaffold(
      body: PullRefresh(
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [SizedBox(height: 80, child: Text('A cloth'))],
        ),
      ),
    ),
  );

  Future<int> dragDown(WidgetTester tester, TargetPlatform platform) async {
    debugDefaultTargetPlatformOverride = platform;
    var asked = 0;
    await tester.pumpWidget(list(() async => asked++));
    await tester.drag(find.text('A cloth'), const Offset(0, 300));
    await tester.pumpAndSettle();
    debugDefaultTargetPlatformOverride = null;
    return asked;
  }

  testWidgets('dragging a list down on a phone refreshes once', (tester) async {
    expect(await dragDown(tester, TargetPlatform.android), 1);
  });

  testWidgets('on a computer dragging refreshes nothing', (tester) async {
    expect(await dragDown(tester, TargetPlatform.windows), 0);
  });

  testWidgets('with nothing to refresh the list is left alone', (tester) async {
    await tester.pumpWidget(list(null));
    expect(find.byType(RefreshIndicator), findsNothing);
  });

  testWidgets('a page closes when what it needs is taken away', (tester) async {
    final folder = Directory.systemTemp.createTempSync('vonky_refresh');
    addTearDown(() => folder.deleteSync(recursive: true));
    final db = LocalDb.inMemory();
    final store = Store(Ledger(db));
    var allowed = true;
    Widget app(int stamp) => AppScope(
      store: store,
      files: DiskPhotos(folder),
      drafts: Drafts(store),
      prefs: Prefs(db),
      sync: null,
      stamp: stamp,
      child: MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => WhileAllowed(
                  may: (_) => allowed,
                  child: const Text('The receipt'),
                ),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.pumpWidget(app(0));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('The receipt'), findsOneWidget);

    // The account changes: the admin has taken the permission away.
    allowed = false;
    await tester.pumpWidget(app(1));
    expect(find.text('The receipt'), findsNothing, reason: 'hidden at once');
    await tester.pumpAndSettle();
    expect(find.text('Open'), findsOneWidget, reason: 'and the page closed');
  });
}
