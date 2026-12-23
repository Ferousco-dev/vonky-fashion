import 'dart:convert';

import 'ledger.dart';
import 'op.dart';
import 'store.dart';

/// The receipt kept with a cloth, exactly as it was written.
class Receipt {
  const Receipt({
    required this.title,
    required this.number,
    required this.client,
    required this.date,
    required this.time,
    required this.item,
    required this.amount,
    required this.deposit,
    required this.note,
  });

  factory Receipt.fromJson(Map<String, Object?> j) => Receipt(
    title: j['title']! as String,
    number: j['number']! as String,
    client: j['client']! as String,
    date: j['date']! as String,
    time: j['time']! as String,
    item: j['item']! as String,
    amount: j['amount']! as int,
    deposit: j['deposit']! as int,
    note: j['note']! as String,
  );

  final String title;
  final String number;
  final String client;
  final String date;
  final String time;
  final String item;
  final int amount;
  final int deposit;
  final String note;

  Map<String, Object?> toJson() => {
    'title': title,
    'number': number,
    'client': client,
    'date': date,
    'time': time,
    'item': item,
    'amount': amount,
    'deposit': deposit,
    'note': note,
  };
}

/// A version of a cloth's receipt and when it was finished.
typedef KeptReceipt = ({Receipt receipt, DateTime at});

extension Receipts on Store {
  /// Every version of this cloth's receipt, newest first.
  List<KeptReceipt> receipts(String garmentId) => [
    for (final row in ledger.db.select(
      'SELECT body, created_at FROM receipts WHERE garment_id = ? '
      'ORDER BY created_at DESC, id DESC',
      [garmentId],
    ))
      (
        receipt: Receipt.fromJson(
          jsonDecode(row['body']! as String) as Map<String, Object?>,
        ),
        at: DateTime.fromMillisecondsSinceEpoch(row['created_at']! as int),
      ),
  ];

  /// The cloths that have a receipt.
  Set<String> withReceipt() => {
    for (final row in ledger.db.select(
      'SELECT DISTINCT garment_id FROM receipts',
    ))
      row['garment_id']! as String,
  };

  /// Keeps this as the newest version of the cloth's receipt. Nothing is
  /// kept when it reads the same as the last one, so opening and closing
  /// a receipt never piles up copies.
  void keepReceipt(String garmentId, Receipt receipt) {
    final last = receipts(garmentId).firstOrNull?.receipt;
    if (last != null &&
        jsonEncode(last.toJson()) == jsonEncode(receipt.toJson())) {
      return;
    }
    ledger.record(Kinds.receiptAdd, Ledger.newId(), {
      'garment_id': garmentId,
      ...receipt.toJson(),
    });
  }
}
