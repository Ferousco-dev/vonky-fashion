import 'package:flutter/widgets.dart';

import '../../core/brand/colors.dart';
import '../../core/brand/mark.dart';
import 'paper_shape.dart';
import 'paper_rows.dart';
import 'paper_stamp.dart';
import 'paper_text.dart';
import 'receipt_form.dart';

/// The receipt, in the print style: logo, shop, number and date, the
/// cloth and its price, the sums and a closing note.
class ReceiptPaper extends StatelessWidget {
  const ReceiptPaper({super.key, required this.form});

  final ReceiptForm form;

  static const width = 350.0;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      _paper(),
      Positioned(right: 20, bottom: 64, child: _stamp()),
    ],
  );

  /// Pressed over the sums once there is a price.
  Widget _stamp() => ListenableBuilder(
    listenable: form,
    builder: (context, _) {
      final word = PaperStamp.wordFor(total: form.total, paid: form.paid);
      if (word == null) return const SizedBox.shrink();
      return IgnorePointer(
        child: PaperStamp(shop: form.title.text, word: word),
      );
    },
  );

  Widget _paper() => PhysicalShape(
    clipper: const PaperEdge(),
    color: VonkyColors.paper,
    shadowColor: VonkyColors.paperShadow,
    elevation: 10,
    child: SizedBox(
      width: width,
      child: ListenableBuilder(
        listenable: form,
        builder: (context, _) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 24),
            const VonkyMark(size: 56, color: VonkyColors.paperInk),
            const SizedBox(height: 12),
            _centre(form.title, size: 27, bold: true),
            const SizedBox(height: 12),
            // The number belongs to the cloth and never changes.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(form.number.text, style: paperStyle()),
            ),
            _centre(form.client),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
              child: Row(
                children: [
                  Expanded(child: _text(form.date, align: TextAlign.right)),
                  Text('  \u2022  ', style: paperStyle()),
                  Expanded(child: _text(form.time)),
                ],
              ),
            ),
            const PaperDashes(),
            paperRow(
              Row(
                children: [
                  Text('1  ', style: paperStyle()),
                  Expanded(child: _text(form.item, hint: 'Cloth')),
                ],
              ),
              _text(form.cost, money: true, hint: '0', align: TextAlign.right),
            ),
            const PaperDashes(),
            paperRow(paperLabel('Subtotal'), paperSum(form.total)),
            paperRow(
              paperLabel('Deposit'),
              _text(
                form.deposit,
                money: true,
                hint: '0',
                align: TextAlign.right,
              ),
            ),
            paperRow(paperLabel('Balance'), paperSum(form.balance)),
            const PaperDashes(),
            paperRow(
              paperLabel('Total', size: 21.7, bold: true),
              paperSum(form.total, size: 21.7, bold: true),
              size: 21.7,
              bold: true,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 9, 24, 18),
              child: _text(form.note, hint: 'Note'),
            ),
            const SizedBox(height: 27),
          ],
        ),
      ),
    ),
  );

  Widget _text(
    TextEditingController c, {
    double size = 16,
    bool bold = false,
    bool money = false,
    String? hint,
    TextAlign align = TextAlign.left,
  }) => PaperText(
    c,
    size: size,
    bold: bold,
    money: money,
    hint: hint,
    align: align,
    locked: form.locked,
  );

  Widget _centre(
    TextEditingController c, {
    double size = 16,
    bool bold = false,
  }) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: _text(c, size: size, bold: bold, align: TextAlign.center),
  );
}
