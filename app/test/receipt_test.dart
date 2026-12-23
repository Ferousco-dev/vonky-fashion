import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vonky_measure/core/format/money_input.dart';
import 'package:vonky_measure/core/format/numbers.dart';
import 'package:vonky_measure/data/ledger.dart';
import 'package:vonky_measure/data/local_db.dart';
import 'package:vonky_measure/data/models.dart';
import 'package:vonky_measure/data/op.dart';
import 'package:vonky_measure/data/receipt.dart';
import 'package:vonky_measure/data/store.dart';
import 'package:vonky_measure/features/receipt/paper_stamp.dart';
import 'package:vonky_measure/features/receipt/receipt_form.dart';
import 'package:vonky_measure/features/receipt/receipt_paper.dart';

Store newStore() => Store(Ledger(LocalDb.inMemory()));

String addCloth(Store store, {int? amount}) => store.addPiece(
  clientName: 'Ada Obi',
  phone: '',
  ageGroup: 'adult',
  kind: 'Agbada',
  photoId: Ledger.newId(),
  amount: amount,
);

void main() {
  test('money is written with commas and read back', () {
    expect(money(25000), '\u20A625,000');
    expect(money(0), '\u20A60');
    expect(readMoney('1,250,000'), 1250000);
    expect(readMoney('-5'), isNull);
    expect(readMoney('12.5'), isNull);
    expect(readMoney('9999999999'), isNull);
  });

  test('the money box keeps digits only and adds commas', () {
    const box = MoneyInput();
    final typed = box.formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(text: '25000x'),
    );
    expect(typed.text, '25,000');
  });

  test('a cloth keeps the amount agreed, and it can be changed', () {
    final store = newStore();
    final id = addCloth(store, amount: 25000);
    expect(store.piece(id)!.amount, 25000);
    store.setAmount(id, 30000);
    expect(store.piece(id)!.amount, 30000);
    final before = store.ledger.waiting().length;
    store.setAmount(id, 30000);
    expect(store.ledger.waiting().length, before, reason: 'same amount');
  });

  test('the newest amount wins, whatever order the changes arrive in', () {
    final store = newStore();
    final id = addCloth(store, amount: 1000);
    Op edit(int amount, int at) => Op(
      opId: Ledger.newId(),
      deviceId: Ledger.newId(),
      kind: Kinds.garmentEdit,
      entityId: id,
      payload: {'amount': amount},
      createdAt: at,
    );
    final later = DateTime.now().millisecondsSinceEpoch + 60000;
    store.ledger.receive([edit(9000, later)], 1);
    store.ledger.receive([edit(4000, later - 30000)], 2);
    expect(store.piece(id)!.amount, 9000);
  });

  test('the receipt adds up and never shows a balance below zero', () {
    final store = newStore();
    final piece = store.piece(addCloth(store, amount: 25000))!;
    final form = ReceiptForm(shop: 'Dev Shop', piece: piece);
    expect(form.total, 25000);
    form.deposit.text = '10,000';
    expect(form.balance, 15000);
    form.deposit.text = '90,000';
    expect(form.balance, 0);
    form.cost.text = '40,000';
    expect(form.total, 40000);
  });

  test('finishing a receipt keeps a version; the same again keeps nothing', () {
    final store = newStore();
    final id = addCloth(store, amount: 25000);
    expect(store.receipts(id), isEmpty);
    final form = ReceiptForm(shop: 'Dev Shop', piece: store.piece(id)!);
    form.deposit.text = '5,000';
    store.keepReceipt(id, form.read());
    store.keepReceipt(id, form.read());
    expect(store.receipts(id), hasLength(1));
    form.deposit.text = '25,000';
    store.keepReceipt(id, form.read());
    final kept = store.receipts(id);
    expect(kept, hasLength(2), reason: 'the earlier one is still there');
    expect(kept.map((v) => v.receipt.deposit).toSet(), {5000, 25000});
  });

  test('the stamp follows the money', () {
    expect(PaperStamp.wordFor(total: 0, paid: 0), isNull);
    expect(PaperStamp.wordFor(total: 100, paid: 0), 'NOT PAID');
    expect(PaperStamp.wordFor(total: 100, paid: 40), 'PART PAID');
    expect(PaperStamp.wordFor(total: 100, paid: 100), 'PAID');
  });

  testWidgets('a receipt can be typed in; an earlier version cannot', (
    tester,
  ) async {
    const piece = Piece(
      id: 'abcdef12-0000-4000-8000-000000000000',
      clientId: 'c',
      clientName: 'Ada Obi',
      kind: 'Agbada',
      amount: 25000,
      versions: 0,
    );
    final form = ReceiptForm(shop: 'Dev Shop', piece: piece);
    await tester.pumpWidget(
      MaterialApp(
        home: SingleChildScrollView(child: ReceiptPaper(form: form)),
      ),
    );
    expect(find.text('Receipt #ABCDEF'), findsOneWidget);
    expect(find.text('2  '), findsNothing, reason: 'one item only');
    final price = find.widgetWithText(CupertinoTextField, '25,000');
    await tester.enterText(price, '31000');
    await tester.pump();
    expect(form.total, 31000);
    final old = ReceiptForm.kept(form.read(), locked: true);
    await tester.pumpWidget(
      MaterialApp(
        home: SingleChildScrollView(child: ReceiptPaper(form: old)),
      ),
    );
    final boxes = tester.widgetList<CupertinoTextField>(
      find.byType(CupertinoTextField),
    );
    expect(boxes.every((box) => box.readOnly), isTrue);
  });
}
