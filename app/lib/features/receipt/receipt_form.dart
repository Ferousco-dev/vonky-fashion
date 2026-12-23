import 'package:flutter/widgets.dart';

import '../../core/format/numbers.dart';
import '../../data/models.dart';
import '../../data/receipt.dart';

const _months = 'Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec';

/// Everything written on a receipt. All of it can be changed by hand and
/// the sums follow the price, except when an earlier version is being
/// looked at: that one is [locked].
class ReceiptForm extends ChangeNotifier {
  /// A fresh receipt for a cloth, dated now.
  ReceiptForm({required String shop, required Piece piece, DateTime? now})
    : locked = false {
    final at = now ?? DateTime.now();
    final hour = at.hour % 12 == 0 ? 12 : at.hour % 12;
    final minute = at.minute.toString().padLeft(2, '0');
    title.text = shop;
    number.text = 'Receipt #${piece.id.substring(0, 6).toUpperCase()}';
    client.text = piece.clientName;
    date.text = '${at.day} ${_months.split(' ')[at.month - 1]} ${at.year}';
    time.text = '$hour:$minute${at.hour < 12 ? 'am' : 'pm'}';
    item.text = piece.kind;
    cost.text = piece.amount == null ? '' : grouped(piece.amount!);
    note.text = 'Thank you!';
    _listen();
  }

  /// The receipt as it was last finished, to carry on from. With [locked]
  /// it is an earlier version and nothing on it can be changed.
  ReceiptForm.kept(Receipt saved, {this.locked = false}) {
    title.text = saved.title;
    number.text = saved.number;
    client.text = saved.client;
    date.text = saved.date;
    time.text = saved.time;
    item.text = saved.item;
    cost.text = grouped(saved.amount);
    deposit.text = saved.deposit == 0 ? '' : grouped(saved.deposit);
    note.text = saved.note;
    _listen();
  }

  final bool locked;

  final title = TextEditingController();
  final number = TextEditingController();
  final client = TextEditingController();
  final date = TextEditingController();
  final time = TextEditingController();
  final item = TextEditingController();
  final cost = TextEditingController();
  final deposit = TextEditingController();
  final note = TextEditingController();

  List<TextEditingController> get _all => [
    title,
    number,
    client,
    date,
    time,
    item,
    cost,
    deposit,
    note,
  ];

  void _listen() {
    cost.addListener(notifyListeners);
    deposit.addListener(notifyListeners);
  }

  int get total => readMoney(cost.text) ?? 0;
  int get paid => readMoney(deposit.text) ?? 0;

  /// What is still owed. Never below zero.
  int get balance => total > paid ? total - paid : 0;

  /// The receipt as written now.
  Receipt read() {
    return Receipt(
      title: title.text.trim(),
      number: number.text.trim(),
      client: client.text.trim(),
      date: date.text.trim(),
      time: time.text.trim(),
      item: item.text.trim(),
      amount: total,
      deposit: paid,
      note: note.text.trim(),
    );
  }

  @override
  void dispose() {
    for (final c in _all) {
      c.dispose();
    }
    super.dispose();
  }
}
