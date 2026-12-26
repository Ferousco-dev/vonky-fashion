import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vonky_measure/core/widgets/round_button.dart';
import 'package:vonky_measure/data/receipt.dart';
import 'package:vonky_measure/features/create/new_piece_sheet.dart';
import 'package:vonky_measure/features/home/piece_tile.dart';
import 'package:vonky_measure/features/piece/history_screen.dart';
import 'package:vonky_measure/features/piece/piece_screen.dart';
import 'package:vonky_measure/features/receipt/receipt_screen.dart';

import 'desk_app.dart';

const n = LogicalKeyboardKey.keyN;
const f = LogicalKeyboardKey.keyF;
const esc = LogicalKeyboardKey.escape;
const ctrl = LogicalKeyboardKey.controlLeft;

Finder button(String label) =>
    find.byWidgetPredicate((w) => w is RoundButton && w.label == label);

bool searching(WidgetTester tester) => tester
    .widget<CupertinoSearchTextField>(find.byType(CupertinoSearchTextField))
    .focusNode!
    .hasFocus;

void main() {
  final windows = TargetPlatformVariant.only(TargetPlatform.windows);
  final form = find.byType(NewPieceSheet);
  final cloth = find.byType(PieceScreen);
  final history = find.byType(HistoryScreen);
  final receipt = find.byType(ReceiptScreen);

  Future<void> openCloth(WidgetTester tester) async {
    await click(tester, find.text('Cloths').first);
    await click(tester, find.byType(PieceTile));
    expect(cloth, findsOneWidget);
  }

  for (final page in ['Customers', 'Cloths']) {
    testWidgets('Ctrl+N and Ctrl+F work on $page', (tester) async {
      await openDesk(tester);
      await click(tester, find.text(page).first);
      await press(tester, f, hold: ctrl);
      expect(searching(tester), isTrue);
      await press(tester, n, hold: ctrl);
      expect(form, findsOneWidget, reason: 'even while searching');
      await press(tester, n, hold: ctrl);
      expect(form, findsOneWidget, reason: 'one form at a time');
      await press(tester, esc);
      expect(form, findsNothing);
    }, variant: windows);
  }

  testWidgets('the shortcuts rest on other pages', (tester) async {
    await openDesk(tester);
    await click(tester, find.text('You').first);
    await press(tester, n, hold: ctrl);
    expect(form, findsNothing);
  }, variant: windows);

  testWidgets(
    'a Mac uses Cmd, not Ctrl',
    (tester) async {
      await openDesk(tester);
      await press(tester, n, hold: ctrl);
      expect(form, findsNothing);
      await press(tester, n, hold: LogicalKeyboardKey.metaLeft);
      expect(form, findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('Esc closes a cloth, also after its sizes were edited', (
    tester,
  ) async {
    await openDesk(tester);
    await openCloth(tester);
    await press(tester, esc);
    expect(cloth, findsNothing);
    await openCloth(tester);
    await click(tester, button('Edit the sizes'));
    await click(tester, button('Done'));
    await press(tester, esc);
    expect(cloth, findsNothing);
  }, variant: windows);

  testWidgets('Esc while typing a size keeps what was typed', (tester) async {
    final store = await openDesk(tester);
    await openCloth(tester);
    await click(tester, button('Edit the sizes'));
    await tester.enterText(find.byType(EditableText).last, '41');
    await settle(tester);
    await press(tester, esc);
    expect(cloth, findsNothing);
    final saved = store.versions(store.pieces().single.id);
    expect(saved, hasLength(2));
    expect(saved.first.values.values, contains(41));
  }, variant: windows);

  testWidgets('Esc closes the history, then the cloth', (tester) async {
    await openDesk(tester);
    await openCloth(tester);
    await tester.drag(find.text('Ada Obi').last, const Offset(0, -400));
    await settle(tester);
    await click(tester, find.text('History'));
    expect(history, findsOneWidget);
    await press(tester, esc);
    expect(history, findsNothing);
    expect(cloth, findsOneWidget);
    await press(tester, esc);
    expect(cloth, findsNothing);
  }, variant: windows);

  testWidgets('a receipt is kept when Esc or Back closes it', (tester) async {
    final store = await openDesk(tester);
    final id = store.pieces().single.id;
    await openCloth(tester);
    final closing = [
      () => press(tester, esc),
      () => tester.binding.handlePopRoute(),
    ];
    for (final (i, close) in closing.indexed) {
      await click(tester, button('Receipt'));
      expect(receipt, findsOneWidget);
      await tester.enterText(find.byType(EditableText).last, 'Note $i');
      await close();
      await settle(tester);
      expect(receipt, findsNothing);
      expect(store.receipts(id), hasLength(i + 1));
    }
  }, variant: windows);
}
