import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:vonky_measure/data/team_api.dart';
import 'package:vonky_measure/desk/cells.dart';
import 'package:vonky_measure/desk/cloth_table.dart';
import 'package:vonky_measure/desk/customer_table.dart';
import 'package:vonky_measure/desk/people_table.dart';

import 'desk_app.dart';

/// Every line of text in [table] that does not fit where it is drawn.
List<String> cutIn(Type table) {
  final lines = find.descendant(
    of: find.byType(table),
    matching: find.byType(RichText),
  );
  return [
    for (final e in lines.evaluate())
      if (e.renderObject case final RenderParagraph line
          when line.getMaxIntrinsicWidth(double.infinity) >
              line.size.width + 0.1)
        line.text.toPlainText(),
  ];
}

void main() {
  final windows = TargetPlatformVariant.only(TargetPlatform.windows);

  setUpAll(() async {
    final satoshi = FontLoader('Satoshi');
    for (final weight in ['Medium', 'Bold', 'Black']) {
      final file = File('assets/fonts/Satoshi-$weight.otf').readAsBytes();
      satoshi.addFont(file.then(ByteData.sublistView));
    }
    await satoshi.load();
  });

  /// Sorts by each heading in turn: the arrow makes a heading wider.
  Future<void> sortByAll(
    WidgetTester tester,
    Type table,
    List<String> heads,
  ) async {
    for (final head in heads) {
      final heading = find.descendant(
        of: find.byType(table),
        matching: find.textContaining(head),
      );
      if (heading.evaluate().isEmpty) continue;
      await click(tester, heading.first);
      expect(cutIn(table), isEmpty, reason: 'sorted by $head');
    }
  }

  for (final width in [900.0, 1092.0, 1280.0, 1536.0]) {
    testWidgets('nothing is cut off, $width wide', (tester) async {
      await openDesk(tester, width: width, amount: 8888888);
      await sortByAll(tester, CustomerTable, [
        'Customer',
        'Cloths',
        'Total agreed',
        'Last cloth',
      ]);
      await click(tester, find.text('Ada Obi').first);
      await sortByAll(tester, ClothTable, [
        'Cloth',
        'Amount',
        'Sizes saved',
        'Added',
      ]);
      expect(
        find.textContaining('Sizes saved'),
        width > 1000 ? findsOneWidget : findsNothing,
      );
      expect(tester.takeException(), isNull);
    }, variant: windows);
  }

  for (final width in [900.0, 1232.0, 1536.0]) {
    testWidgets('the People table keeps its words, $width wide', (
      tester,
    ) async {
      // What the sidebar and the page's edges leave for the table.
      tester.view.physicalSize = Size(width - 320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Person person(String name, {bool admin = false, bool asking = false}) =>
          Person(
            id: name,
            name: name,
            email: 'ada@example.test',
            admin: admin,
            pending: asking,
            perms: const {'see_sizes'},
          );
      final turnedDown = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(fontFamily: 'Satoshi'),
          home: Material(
            child: PeopleTable(
              people: [
                person('Adebisi Okonkwo', admin: true),
                person('Bola Ade'),
                person('Chidi Eze', asking: true),
              ],
              onLetIn: (_) {},
              onTurnDown: (p) => turnedDown.add(p.name),
              onTakeOut: (_) {},
              onPerms: (_, _) {},
            ),
          ),
        ),
      );
      expect(cutIn(PeopleTable), isEmpty);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Turn down'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Turn down'));
      expect(turnedDown, ['Chidi Eze'], reason: 'reached by scrolling');
    }, variant: windows);
  }

  testWidgets('the longest date fits its column', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: DefaultTextStyle(
          style: const TextStyle(fontFamily: 'Satoshi'),
          child: Center(child: tableText('Yesterday 08:08')),
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(Padding)).width,
      lessThanOrEqualTo(dateWidth),
    );
  });
}
